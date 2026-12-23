import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:gojatrarider/app/data/config/appcolor.dart';
import 'package:gojatrarider/app/data/config/app_typography.dart';
import '../../../home/controllers/home_controller.dart';
import '../../controllers/accept_ride_controller.dart';

class RideMapHeaderWidget extends GetView<AcceptRideController> {
  const RideMapHeaderWidget({super.key});

  Widget _buildGoogleMap({required bool isFullScreen}) {
    return Obx(() {
      final ride = controller.currentRide.value;
      final home = Get.isRegistered<HomeController>()
          ? Get.find<HomeController>()
          : null;
      final captainLat = home?.currentLat.value ?? 22.6968;
      final captainLng = home?.currentLng.value ?? 88.4526;
      final pLat = ride?.pickupLat;
      final pLng = ride?.pickupLng;
      final dLat = ride?.dropLat;
      final dLng = ride?.dropLng;

      final target = (pLat != null && pLng != null)
          ? LatLng(pLat, pLng)
          : LatLng(captainLat, captainLng);

      final markers = <Marker>{
        Marker(
          markerId: const MarkerId('captain'),
          position: LatLng(captainLat, captainLng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: const InfoWindow(title: 'You (Captain)'),
        ),
        if (pLat != null && pLng != null)
          Marker(
            markerId: const MarkerId('pickup'),
            position: LatLng(pLat, pLng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen,
            ),
            infoWindow: InfoWindow(
              title: 'Pickup',
              snippet: ride?.pickupAddress ?? '',
            ),
          ),
        if (dLat != null && dLng != null)
          Marker(
            markerId: const MarkerId('drop'),
            position: LatLng(dLat, dLng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(
              title: 'Dropoff',
              snippet: ride?.dropoffAddress ?? '',
            ),
          ),
      };

      final polylines = <Polyline>{};
      if (pLat != null && pLng != null) {
        final pts = <LatLng>[
          LatLng(captainLat, captainLng),
          LatLng(pLat, pLng),
          if (dLat != null && dLng != null) LatLng(dLat, dLng),
        ];
        polylines.add(
          Polyline(
            polylineId: const PolylineId('captain_route'),
            points: pts,
            color: AppColors.deepForestGreen,
            width: isFullScreen ? 5 : 4,
          ),
        );
      }

      return GoogleMap(
        initialCameraPosition: CameraPosition(
          target: target,
          zoom: isFullScreen ? 14.5 : 13.8,
        ),
        markers: markers,
        polylines: polylines,
        myLocationEnabled: true,
        myLocationButtonEnabled: isFullScreen,
        zoomControlsEnabled: isFullScreen,
        compassEnabled: isFullScreen,
        mapToolbarEnabled: isFullScreen,
      );
    });
  }

  void _openFullScreenMap(BuildContext context) {
    Get.dialog(
      Dialog.fullscreen(
        child: Scaffold(
          backgroundColor: AppColors.warmIvory,
          body: Stack(
            children: [
              Positioned.fill(child: _buildGoogleMap(isFullScreen: true)),
              Positioned(
                top: MediaQuery.of(context).padding.top + 12.h,
                left: 16.w,
                right: 16.w,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: AppColors.softWhite,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.warmBeige,
                            width: 1.w,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10.r,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Iconsax.arrow_left,
                            size: 20.sp,
                            color: AppColors.nearBlack,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepForestGreen,
                        borderRadius: BorderRadius.circular(999.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 10.r,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        'Live Trip Map'.tr,
                        style: AppTypography.recommendedBadge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(24.r),
                      child: Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: AppColors.softWhite,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.warmBeige,
                            width: 1.w,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10.r,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Iconsax.maximize_4,
                            size: 18.sp,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      useSafeArea: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          // Real Google Map
          Positioned.fill(child: _buildGoogleMap(isFullScreen: false)),

          // Top Header Action Overlay
          Positioned(
            top: 48.h,
            left: 16.w,
            right: 16.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back / Close button
                InkWell(
                  onTap: () => Get.back(),
                  borderRadius: BorderRadius.circular(22.r),
                  child: Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.warmBeige, width: 1.w),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10.r,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Iconsax.arrow_left,
                        size: 20.sp,
                        color: AppColors.nearBlack,
                      ),
                    ),
                  ),
                ),

                // Duty Status Pill
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    borderRadius: BorderRadius.circular(999.r),
                    border: Border.all(color: AppColors.warmBeige, width: 1.w),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8.r,
                        height: 8.r,
                        decoration: const BoxDecoration(
                          color: AppColors.freshGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'CAPTAIN ON DUTY'.tr,
                        style: AppTypography.recommendedBadge.copyWith(
                          color: AppColors.deepForestGreen,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

                // Full-screen Map Expand Button
                InkWell(
                  onTap: () => _openFullScreenMap(context),
                  borderRadius: BorderRadius.circular(22.r),
                  child: Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.warmBeige, width: 1.w),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10.r,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Iconsax.maximize_4,
                        size: 20.sp,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Pickup ETA Tag floating on Map
          Positioned(
            top: 102.h,
            left: 16.w,
            child: Obx(() {
              final ride = controller.currentRide.value;
              if (ride == null) return const SizedBox.shrink();
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.forestCharcoal,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 10.r,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.timer_1,
                      size: 14.sp,
                      color: AppColors.champagneGold,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'Pickup @min min (@km km)'.trParams({
                        'min': '${ride.pickupEtaMinutes}',
                        'km': '${ride.pickupDistanceKm}',
                      }),
                      style: AppTypography.legalCopy.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
