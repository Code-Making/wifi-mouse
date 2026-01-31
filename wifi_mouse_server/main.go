package main

import (
	"fmt"
	"log"
	"net"
	"net/http"
	"os"
	"strings"
	"time"

	"github.com/go-vgo/robotgo"
	"github.com/gorilla/websocket"
	"github.com/grandcat/zeroconf"
)

const (
	SERVICE_NAME = "Touchpad-Server"
	SERVICE_TYPE = "_touchpad._tcp"
	SERVICE_PORT = 8080
)

// -------------------- WebSocket Upgrader --------------------
var upgrader = websocket.Upgrader{
	ReadBufferSize:  1024,
	WriteBufferSize: 1024,
	CheckOrigin: func(r *http.Request) bool {
		return true // local network only
	},
}

// -------------------- Get Local IP --------------------
func getLocalIP() string {
	addrs, err := net.InterfaceAddrs()
	if err != nil {
		return "unknown"
	}

	for _, addr := range addrs {
		if ipNet, ok := addr.(*net.IPNet); ok &&
			!ipNet.IP.IsLoopback() &&
			ipNet.IP.To4() != nil {
			return ipNet.IP.String()
		}
	}
	return "unknown"
}

// -------------------- mDNS Advertisement --------------------
func advertiseService() {
	hostname, _ := os.Hostname()
	ip := getLocalIP()

	server, err := zeroconf.Register(
		SERVICE_NAME,
		SERVICE_TYPE,
		"local.",
		SERVICE_PORT,
		[]string{
			fmt.Sprintf("name=%s", hostname),
			fmt.Sprintf("ip=%s", ip),
			"path=/ws",
			"fallback=true",
		},
		nil,
	)

	if err != nil {
		// log.Println("⚠ mDNS failed (fallback will be used):", err)
		return
	}

	// log.Println("✅ mDNS advertised:", SERVICE_TYPE, "→", ip, ":", SERVICE_PORT)

	go func() {
		<-time.After(24 * time.Hour)
		server.Shutdown()
	}()
}

// -------------------- WebSocket Handler --------------------
func wsHandler(w http.ResponseWriter, r *http.Request) {
	conn, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		// log.Println("Upgrade error:", err)
		return
	}
	defer conn.Close()

	hostname, _ := os.Hostname()
	ip := getLocalIP()

	// Send handshake (client MUST save this)
	welcomeMsg := fmt.Sprintf(
		"WELCOME:name=%s;ip=%s;port=%d",
		hostname,
		ip,
		SERVICE_PORT,
	)

	conn.WriteMessage(websocket.TextMessage, []byte(welcomeMsg))
	// log.Println("Client connected from:", r.RemoteAddr)

	for {
		_, msg, err := conn.ReadMessage()
		if err != nil {
			// log.Println("Client disconnected:", err)
			return
		}

		message := string(msg)

		switch {
		case strings.HasPrefix(message, "MOVE:"):
			var dx, dy int
			fmt.Sscanf(message, "MOVE:%d,%d", &dx, &dy)
			robotgo.MoveRelative(dx, dy)

		case message == "CLICK:left":
			robotgo.Click("left")

		case message == "CLICK:right":
			robotgo.Click("right")

		case message == "CLICK:middle":
			robotgo.Click("middle")

		case strings.HasPrefix(message, "SCROLL:"):
			var x, y int
			fmt.Sscanf(message, "SCROLL:%d,%d", &x, &y)
			robotgo.Scroll(x, y)

		case message == "DOWN:left":
			robotgo.Toggle("left", "down")

		case message == "UP:left":
			robotgo.Toggle("left", "up")

		case message == "DOWN:middle":
			robotgo.Toggle("middle", "down")

		case message == "UP:middle":
			robotgo.Toggle("middle", "up")

		default:
			// log.Println("⚠ Unknown message:", message)
		}
	}
}

// -------------------- Main --------------------
func main() {
	// log.Println("Touchpad server starting...")

	// Start mDNS (non-blocking & safe)
	advertiseService()

	http.HandleFunc("/ws", wsHandler)

	// ip := getLocalIP()
	// log.Println("🌐 WebSocket ready at:")
	// log.Printf("   ws://%s:%d/ws\n", ip, SERVICE_PORT)

	log.Fatal(http.ListenAndServe(
		fmt.Sprintf(":%d", SERVICE_PORT),
		nil,
	))
}
