import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:syncfusion_flutter_maps/maps.dart';

import 'package:teraschool/ui/frontend/constants.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import '../../../utility/text_style.dart';

class TrustedByCountry extends StatefulWidget {
  const TrustedByCountry({super.key});

  @override
  State<TrustedByCountry> createState() => _TrustedByCountryState();
}

class _TrustedByCountryState extends State<TrustedByCountry> {
  // -----------------------------------------------------------------------
  // 1. LIST OF TRUSTED INDONESIAN PROVINCES
  // -----------------------------------------------------------------------
  final List<String> _trustedProvinces = [
    'Jawa Barat',
    'Jawa Tengah',
    'Jawa Timur',
    'Daerah Istimewa Yogyakarta',
    'DKI Jakarta',
    'Banten',
    'Bali',
    'Gorontalo',
  ];

  late MapShapeSource _mapSource;
  late MapZoomPanBehavior _zoomPanBehavior;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _zoomPanBehavior = MapZoomPanBehavior(
      enablePinching: true,
      enablePanning: true,
      enableDoubleTapZooming: true,
      minZoomLevel: 1.0,
      maxZoomLevel: 8.0,
      zoomLevel: 1,
      showToolbar: false,
    );

    _loadMapData();
  }

  // -----------------------------------------------------------------------
  // 2. LOAD GEO-JSON + BUILD MAP SOURCE (Indonesian Provinces)
  // -----------------------------------------------------------------------
  Future<void> _loadMapData() async {
    try {
      // 2.1 Load the Indonesian provinces GeoJSON
      final String geoJsonString = await rootBundle.loadString('assets/38_indonesia_province.json');
      final Map<String, dynamic> geoJson = jsonDecode(geoJsonString);
      final List<dynamic> features = geoJson['features'];

      // 2.2 Build list of ProvinceData
      final List<ProvinceData> provinceData = features.map((feature) {
        final String provinceName = feature['properties']['PROVINSI'] as String;
        final int count = _trustedProvinces.contains(provinceName) ? 1 : 0;
        return ProvinceData(province: provinceName, count: count);
      }).toList();

      // 2.3 Create MapShapeSource for provinces
      _mapSource = MapShapeSource.asset(
        'assets/38_indonesia_province.json',
        shapeDataField: 'PROVINSI',
        dataCount: provinceData.length,
        primaryValueMapper: (int index) => provinceData[index].province,
        shapeColorValueMapper: (int index) {
          return provinceData[index].count == 1 ? kPrimaryColor.withValues(alpha: 0.8) : kGreyDark;
        },
        // bubbleSizeMapper: (int index) {
        //   return provinceData[index].count == 1 ? 14.0 : 0.0;
        // },
        // bubbleColorValueMapper: (int index) {
        //   return provinceData[index].count == 1 ? kPrimaryColor.withOpacity(0.7) : Colors.transparent;
        // },
      );

      setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading province map data: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveBuilder.isDesktop(context);
    final double horizontalPadding = isDesktop ? desktopContentPadding : kSpacing;
    final double verticalPadding = isDesktop ? 60 : kSpacing;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        children: [
          // --------------------------------------------------------------
          // 3. HEADLINE + SUBTITLE
          // --------------------------------------------------------------
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 100 : 0,
              vertical: 20,
            ),
            child: Column(
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: bodySemiBold(fontSize: ResponsiveBuilder.isDesktop(context) ? 38 : 28, height: 1.1),
                    children: [
                      const TextSpan(text: 'Trusted by'),
                      TextSpan(
                        text: ' 1,500+ ',
                        style: const TextStyle(color: kPrimaryColor),
                      ),
                      const TextSpan(text: 'Institutions Across Indonesia'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Media Sekolah delivers digital solutions trusted by schools in provinces nationwide, enhancing education through innovation.',
                  style: body(
                    fontSize: 16,
                    height: 1.6,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // --------------------------------------------------------------
          // 4. INDONESIA PROVINCE MAP
          // --------------------------------------------------------------
          _isLoading
              ? const LoadingAnimationWidget()
              : AspectRatio(
                  aspectRatio: 16 / 9,
                  child: SfMaps(
                    layers: [
                      MapShapeLayer(
                        source: _mapSource,
                        zoomPanBehavior: _zoomPanBehavior,
                        strokeColor: Colors.white,
                        strokeWidth: 1,
                        showDataLabels: false,
                        bubbleSettings: const MapBubbleSettings(
                          minRadius: 0,
                          maxRadius: 20,
                          strokeColor: Colors.white,
                          strokeWidth: 2.0,
                        ),
                        tooltipSettings: const MapTooltipSettings(
                          color: Colors.white,
                          strokeColor: Colors.grey,
                          strokeWidth: 1,
                        ),
                        shapeTooltipBuilder: (BuildContext context, int index) {
                          final String province = _mapSource.primaryValueMapper!(index);
                          final bool isTrusted = _trustedProvinces.contains(province);

                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  province,
                                  style: bodyBold(
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                if (isTrusted)
                                  Text(
                                    'Trusted Partner',
                                    style: TextStyle(
                                      color: kPrimaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  )
                                else
                                  Text(
                                    'Coming Soon',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Helper model for Indonesian Provinces
// -----------------------------------------------------------------------
class ProvinceData {
  final String province;
  final int count; // 1 = trusted, 0 = not yet

  ProvinceData({required this.province, required this.count});
}
