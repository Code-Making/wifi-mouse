package main

import "github.com/go-vgo/robotgo"

func main() {
	x, y := robotgo.GetMousePos()
	robotgo.Move(x+50, y+50)
}
