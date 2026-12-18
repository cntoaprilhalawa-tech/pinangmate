import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/services/nominatim_service.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;
import 'location_picker_view_model.dart';

const _pusatTanjungpinang = LatLng(0.92, 104.45);

class LocationPickerPage extends StatelessWidget {
  const LocationPickerPage({super.key, this.initial});

  final LatLng? initial;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LocationPickerViewModel(
        c.read<NominatimService>(),
        initial: initial,
      ),
      child: _PickerBody(initial: initial),
    );
  }
}

class _PickerBody extends StatefulWidget {
  const _PickerBody({required this.initial});

  final LatLng? initial;

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  final _map = MapController();
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    _map.dispose();
    super.dispose();
  }

  void _cari() {
    FocusScope.of(context).unfocus();
    context.read<LocationPickerViewModel>().search(_query.text);
  }

  void _pilih(GeoResult r) {
    context.read<LocationPickerViewModel>().pilihHasil(r);
    _map.move(LatLng(r.lat, r.lng), 17);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LocationPickerViewModel>();
    final pin = vm.pin;

    return Scaffold(
      backgroundColor: h.AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: h.AppColors.warmIvory,
        foregroundColor: h.AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Pilih lokasi',
          style: h.AppTheme.serif(
            size: 20,
            color: h.AppColors.darkGreen,
          ),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.initial ?? _pusatTanjungpinang,
              initialZoom: widget.initial == null ? 13 : 16,
              onTap: (tapPosition, point) =>
                  context.read<LocationPickerViewModel>().setPin(point),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.pinangmate.pinangmate',
              ),
              if (pin != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: pin,
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: Icon(
                        Icons.location_on,
                        size: 48,
                        color: h.AppColors.danger,
                      ),
                    ),
                  ],
                ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(
                      Uri.parse('https://openstreetmap.org/copyright'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Column(
              children: [
                Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(28),
                  color: h.AppColors.white,
                  child: TextField(
                    controller: _query,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _cari(),
                    style: h.AppTheme.sans(
                      size: 13.5,
                      color: h.AppColors.ink,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari tempat, lalu tekan cari',
                      hintStyle: h.AppTheme.sans(
                        size: 13,
                        color: h.AppColors.muted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: h.AppColors.emerald,
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Cari',
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          color: h.AppColors.emerald,
                        ),
                        onPressed: _cari,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                if (vm.searching)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: LinearProgressIndicator(
                      color: h.AppColors.emerald,
                      backgroundColor: h.AppColors.paleGold,
                    ),
                  ),
                if (vm.message != null)
                  hc.HeritageCard(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      vm.message!,
                      style: h.AppTheme.sans(
                        size: 12.5,
                        color: h.AppColors.ink,
                      ),
                    ),
                  ),
                if (vm.results.isNotEmpty)
                  hc.HeritageCard(
                    margin: const EdgeInsets.only(top: 6),
                    padding: EdgeInsets.zero,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: vm.results.length,
                        separatorBuilder: (context, i) => const Divider(
                          height: 1,
                          color: h.AppColors.ivoryBorder,
                        ),
                        itemBuilder: (context, i) {
                          final r = vm.results[i];
                          return ListTile(
                            dense: true,
                            leading: const Icon(
                              Icons.place_outlined,
                              color: h.AppColors.emerald,
                            ),
                            title: Text(
                              r.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: h.AppTheme.sans(
                                size: 12.5,
                                color: h.AppColors.darkGreen,
                              ),
                            ),
                            onTap: () => _pilih(r),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              elevation: 6,
              color: h.AppColors.white,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pin == null
                            ? 'Ketuk peta untuk menaruh pin'
                            : '${pin.latitude.toStringAsFixed(6)}, ${pin.longitude.toStringAsFixed(6)}',
                        style: h.AppTheme.sans(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: h.AppColors.darkGreen,
                        ),
                      ),
                      if (vm.alamat != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          vm.alamat!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: h.AppTheme.sans(
                            size: 11.5,
                            color: h.AppColors.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: hc.GoldButton(
                          label: 'Gunakan lokasi ini',
                          icon: Icons.check_circle_outline_rounded,
                          onPressed: pin == null
                              ? null
                              : () => context.pop(vm.hasil()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}