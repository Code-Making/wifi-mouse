import 'dart:async';
import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class TouchpadController extends GetxController {
  // ---------------- UI STATE ----------------
  final isConnected = false.obs;
  final statusText = "Searching for PC…".obs;
  final statusColor = Rx<Color>(Colors.orange);
  final connectedDeviceName = "".obs;

  final isDragging = false.obs;
  final currentFingerPosition = Rx<Offset?>(null);
  final scrollSesitivity = 1.0.obs;

  Offset? _lastPosition;
  Offset? get lastPosition => _lastPosition;
  set setLastPosition(Offset? value) => _lastPosition = value;

  // ---------------- NETWORK ----------------
  WebSocketChannel? _channel;
  BonsoirDiscovery? _discovery;
  StreamSubscription? _discoverySub;

  bool _connecting = false;
  bool _disposed = false;

  // 🔁 FALLBACK (replace later with SharedPreferences)
  final String fallbackIp = "172.20.10.7"; // change if needed
  final int fallbackPort = 8080;

  // ---------------- LIFECYCLE ----------------
  @override
  void onInit() {
    super.onInit();
    _connect();
  }

  @override
  void onClose() {
    _disposed = true;
    _stopDiscovery();
    _channel?.sink.close();
    super.onClose();
  }

  // ---------------- PERMISSIONS ----------------
  Future<void> _requestPermissions() async {
    await Permission.locationWhenInUse.request();
    await Permission.nearbyWifiDevices.request();
  }

  // ---------------- CONNECTION FLOW ----------------
  void _connect() async {
    if (_connecting || _disposed) return;
    _connecting = true;

    statusText.value = "Searching for PC…";
    statusColor.value = Colors.orange;

    await _requestPermissions();

    // Start fallback immediately
    _connectFallback();

    // Start mDNS (optional)
    _startDiscovery();

    _connecting = false;
  }

  // ---------------- FALLBACK ----------------
  void _connectFallback() {
    if (isConnected.value) return;
    final uri = "ws://$fallbackIp:$fallbackPort/ws";
    _connectWebSocket(uri, deviceName: "Last Connected PC");
  }

  // ---------------- mDNS ----------------
  void _startDiscovery() async {
    _discovery = BonsoirDiscovery(
      type: '_touchpad._tcp',
      printLogs: true,
    );

    await _discovery!.initialize();

    _discoverySub = _discovery!.eventStream!.listen(
          (event) async {
        if (_disposed || isConnected.value) return;

        if (event is BonsoirDiscoveryServiceFoundEvent) {
          await event.service
              .resolve(_discovery!.serviceResolver);
        }

        if (event is BonsoirDiscoveryServiceResolvedEvent) {
          final service = event.service;
          if (service.host == null || service.port == null) return;

          final uri = "ws://${service.host}:${service.port}/ws";
          _connectWebSocket(
            uri,
            deviceName:
            service.attributes['name'] ??
                service.name ??
                "PC",
          );
        }
      },
      onError: (_) {
        // ❗ mDNS failure is NORMAL → ignore
      },
    );

    try {
      await _discovery!.start();
    } catch (_) {
      // ignore error 4
    }
  }

  void _stopDiscovery() {
    _discoverySub?.cancel();
    _discovery?.stop();
    _discovery = null;
  }

  // ---------------- WEBSOCKET ----------------
  void _connectWebSocket(String uri,
      {required String deviceName}) {
    if (isConnected.value) return;

    try {
      final channel = WebSocketChannel.connect(Uri.parse(uri));

      channel.stream.listen(
            (data) {
          final msg = data.toString().trim();

          if (msg.startsWith("WELCOME")) {
            _channel = channel;
            isConnected.value = true;
            connectedDeviceName.value = deviceName;
            statusText.value = "Connected to $deviceName";
            statusColor.value = Colors.greenAccent;
            _stopDiscovery();
          }
        },
        onError: (_) => _handleDisconnect(),
        onDone: _handleDisconnect,
      );
    } catch (_) {
      // ignore
    }
  }

  void _handleDisconnect() {
    if (_disposed) return;

    isConnected.value = false;
    statusText.value = "Disconnected";
    statusColor.value = Colors.red;

    _channel?.sink.close();
    _channel = null;

    Future.delayed(const Duration(seconds: 3), _connect);
  }

  // ---------------- TOUCHPAD SENDERS ----------------
  void sendDelta(double dx, double dy) {
    if (!isConnected.value) return;
    final ix = dx.round();
    final iy = dy.round();
    if (ix == 0 && iy == 0) return;
    _channel!.sink.add("MOVE:$ix,$iy");
  }

  void sendScroll(int dx, int dy) {
    if (!isConnected.value) return;
    final sx = (dx * scrollSesitivity.value).round();
    final sy = (dy * scrollSesitivity.value).round();
    _channel!.sink.add("SCROLL:$sx,$sy");
    HapticFeedback.vibrate();
  }

  void sendClick(String button) {
    if (!isConnected.value) return;
    _channel!.sink.add("CLICK:$button");
    HapticFeedback.lightImpact();
  }

  void sendMouseDown() {
    if (!isConnected.value) return;
    _channel!.sink.add("DOWN:left");
  }

  void sendMouseUP() {
    if (!isConnected.value) return;
    _channel!.sink.add("UP:left");
  }
}
