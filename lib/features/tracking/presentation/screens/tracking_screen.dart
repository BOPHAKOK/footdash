// lib/features/tracking/presentation/screens/tracking_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../../../../core/theme/app_theme.dart';

const _wsUrl = String.fromEnvironment(
  'WS_URL',
  defaultValue: 'ws://10.0.2.2:8080/ws/websocket',
);

class TrackingScreen extends ConsumerStatefulWidget {
  final String orderId;
  const TrackingScreen({super.key, required this.orderId});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  GoogleMapController? _mapCtrl;
  StompClient? _stomp;
  LatLng? _driverPos;
  String _status = 'OUT_FOR_DELIVERY';
  bool _connected = false;

  final _statusSteps = const [
    'CONFIRMED',
    'PREPARING',
    'READY_FOR_PICKUP',
    'PICKED_UP',
    'OUT_FOR_DELIVERY',
    'DELIVERED',
  ];

  @override
  void initState() {
    super.initState();
    _connectWs();
  }

  void _connectWs() {
    _stomp = StompClient(
      config: StompConfig(
        url: _wsUrl,
        onConnect: _onConnect,
        onDisconnect: (_) => setState(() => _connected = false),
        onWebSocketError: (e) => debugPrint('WS error: $e'),
      ),
    );
    _stomp!.activate();
  }

  void _onConnect(StompFrame frame) {
    setState(() => _connected = true);
    _stomp!.subscribe(
      destination: '/topic/tracking/${widget.orderId}',
      callback: (frame) {
        if (frame.body == null) return;
        // Parse {"lat": 11.56, "lng": 104.91}
        final parts = frame.body!
            .replaceAll(RegExp(r'[{}" ]'), '')
            .split(',');
        double? lat, lng;
        for (final p in parts) {
          final kv = p.split(':');
          if (kv.length == 2) {
            if (kv[0] == 'lat') lat = double.tryParse(kv[1]);
            if (kv[0] == 'lng') lng = double.tryParse(kv[1]);
          }
        }
        if (lat != null && lng != null) {
          final newPos = LatLng(lat, lng);
          setState(() => _driverPos = newPos);
          _mapCtrl?.animateCamera(CameraUpdate.newLatLng(newPos));
        }
      },
    );
  }

  @override
  void dispose() {
    _stomp?.deactivate();
    _mapCtrl?.dispose();
    super.dispose();
  }

  int get _currentStep =>
      _statusSteps.indexWhere((s) => s == _status).clamp(0, _statusSteps.length - 1);

  @override
  Widget build(BuildContext context) {
    const deliveryPos = LatLng(11.5564, 104.9282); // Phnom Penh default

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: (_connected ? AppColors.success : AppColors.error)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    color: _connected ? AppColors.success : AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _connected ? 'Live' : 'Connecting…',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _connected ? AppColors.success : AppColors.error,
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Map ──────────────────────────────────────────
          Expanded(
            flex: 3,
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(11.5564, 104.9282),
                zoom: 14,
              ),
              onMapCreated: (c) => _mapCtrl = c,
              markers: {
                if (_driverPos != null)
                  Marker(
                    markerId: const MarkerId('driver'),
                    position: _driverPos!,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueOrange),
                    infoWindow: const InfoWindow(title: 'Driver'),
                  ),
                const Marker(
                  markerId: MarkerId('you'),
                  position: deliveryPos,
                  infoWindow: InfoWindow(title: 'Your location'),
                ),
              },
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),

          // ── Status card ──────────────────────────────────
          Expanded(
            flex: 2,
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Order status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      )),
                  const SizedBox(height: 16),

                  // Status timeline
                  Row(
                    children: List.generate(_statusSteps.length, (i) {
                      final done = i <= _currentStep;
                      final active = i == _currentStep;
                      return Expanded(
                        child: Row(children: [
                          Container(
                            width: active ? 20 : 14,
                            height: active ? 20 : 14,
                            decoration: BoxDecoration(
                              color: done
                                  ? AppColors.primary
                                  : AppColors.divider,
                              shape: BoxShape.circle,
                              border: active
                                  ? Border.all(
                                      color: AppColors.primary, width: 3)
                                  : null,
                            ),
                            child: active
                                ? null
                                : done
                                    ? const Icon(Icons.check,
                                        size: 8, color: Colors.white)
                                    : null,
                          ),
                          if (i < _statusSteps.length - 1)
                            Expanded(
                              child: Container(
                                height: 2,
                                color: i < _currentStep
                                    ? AppColors.primary
                                    : AppColors.divider,
                              ),
                            ),
                        ]),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _status.replaceAll('_', ' '),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),

                  // Driver info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: const Icon(Icons.person_rounded,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Your Driver',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                )),
                            Text('~25 min away',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                )),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.phone_rounded,
                              color: Colors.white, size: 18),
                        ),
                        onPressed: () {},
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
