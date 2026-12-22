import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/env.dart';
import '../../../core/widgets/common.dart';
import '../data/orders_repository.dart';

/// Live driver position for the customer's own active delivery (polled every 10 s).
class TrackingPage extends ConsumerStatefulWidget {
  const TrackingPage({super.key, required this.order});
  final String order;

  @override
  ConsumerState<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends ConsumerState<TrackingPage> {
  Timer? _timer;
  Map<String, dynamic>? _data;
  GoogleMapController? _map;

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    try {
      final d = await ref.read(ordersRepositoryProvider).deliveryLocation(widget.order);
      if (!mounted) return;
      setState(() => _data = d);
      final driver = d['driver'] as Map?;
      if (driver != null) {
        _map?.animateCamera(CameraUpdate.newLatLng(LatLng((driver['latitude'] as num).toDouble(), (driver['longitude'] as num).toDouble())));
      }
      if (d['tracking'] != true) _timer?.cancel();
    } catch (_) {/* keep last known position */}
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final driver = _data?['driver'] as Map?;
    final dest = _data?['destination'] as Map?;
    final markers = <Marker>{
      if (driver != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: LatLng((driver['latitude'] as num).toDouble(), (driver['longitude'] as num).toDouble()),
          rotation: (driver['heading_degrees'] as num?)?.toDouble() ?? 0,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      if (dest?['latitude'] != null)
        Marker(markerId: const MarkerId('home'), position: LatLng((dest!['latitude'] as num).toDouble(), (dest['longitude'] as num).toDouble())),
    };
    return Scaffold(
      appBar: AppBar(title: Text(t.trackDelivery)),
      body: _data == null
          ? const Center(child: CircularProgressIndicator())
          : _data!['tracking'] != true || driver == null
              ? EmptyView(message: t.trackingUnavailable, icon: Icons.location_off_outlined)
              : kIsWeb || !Env.mapsEnabled
                  ? EmptyView(
                      message: '${t.driverOnTheWay}\n${context.label(_data!['status'])}',
                      icon: Icons.local_shipping_outlined,
                      action: FilledButton.icon(
                        icon: const Icon(Icons.map_outlined),
                        label: Text(t.openInMaps),
                        onPressed: () => launchUrl(
                          Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '${driver['latitude']},${driver['longitude']}'}),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    )
                  : Column(children: [
                  Expanded(
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(target: markers.first.position, zoom: 14),
                      markers: markers,
                      onMapCreated: (c) => _map = c,
                    ),
                  ),
                  BottomBar(
                    child: Row(children: [
                      Icon(Icons.local_shipping, color: context.colors.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(t.driverOnTheWay, style: context.text.titleMedium)),
                      StatusChip('${_data!['status']}'),
                    ]),
                  ),
                ]),
    );
  }
}
