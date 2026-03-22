import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/services/location_service.dart';
import '../../../blood_requests/providers/blood_request_provider.dart';
import '../../../../shared/services/blood_request_model.dart';

class NearbyRequestsMapScreen extends ConsumerWidget {
  const NearbyRequestsMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationAsync = ref.watch(currentLocationProvider);
    final requestsAsync = ref.watch(bloodRequestsProvider(50));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            locationAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
              error: (e, _) => Center(
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_off, color: AppColors.error, size: 48),
                      const SizedBox(height: AppSpacing.md),
                      Text('Location unavailable', style: AppTypography.body),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Please enable location services', style: AppTypography.caption),
                    ],
                  ),
                ),
              ),
              data: (position) {
                final center = position != null
                    ? LatLng(position.latitude, position.longitude)
                    : const LatLng(19.0760, 72.8777);

                return FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 13.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.bloodconnect.app',
                    ),
                    if (position != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(position.latitude, position.longitude),
                            width: 40,
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.3),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.my_location, color: Colors.blue),
                            ),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
            Positioned(
              top: AppSpacing.lg,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              child: GlassCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text('Search nearby requests...', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.filter_list, color: AppColors.accent),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: AppSpacing.xl,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 180,
                child: requestsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (requests) {
                    if (requests.isEmpty) {
                      return Center(
                        child: Text('No nearby requests', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                      );
                    }

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      itemCount: requests.length > 5 ? 5 : requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.md),
                          child: GlassCard(
                            isUrgent: request.urgency == Urgency.urgent,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            onTap: () {},
                            child: SizedBox(
                              width: 200,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(request.bloodType, style: AppTypography.mono),
                                      ),
                                      if (request.urgency == Urgency.urgent) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.error.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text('URGENT', style: AppTypography.caption.copyWith(color: AppColors.error, fontSize: 10)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(request.receiverName, style: AppTypography.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text(request.location, style: AppTypography.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const Spacer(),
                                  Text('${request.unitsNeeded} unit${request.unitsNeeded > 1 ? 's' : ''} needed', style: AppTypography.caption),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
