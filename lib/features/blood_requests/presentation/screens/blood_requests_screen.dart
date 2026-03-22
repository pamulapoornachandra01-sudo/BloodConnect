import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/blood_requests/providers/blood_request_provider.dart';
import '../../../../shared/services/blood_request_model.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/blood_type_badge.dart';
import '../../../../shared/widgets/urgent_badge.dart';
import '../../../../shared/widgets/shimmer_loading.dart';

class BloodRequestsScreen extends ConsumerStatefulWidget {
  const BloodRequestsScreen({super.key});

  @override
  ConsumerState<BloodRequestsScreen> createState() => _BloodRequestsScreenState();
}

class _BloodRequestsScreenState extends ConsumerState<BloodRequestsScreen> {
  String? _selectedFilter;
  String _searchQuery = '';
  int _limit = 20;
  final _searchController = TextEditingController();

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(bloodRequestsProvider(_limit));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Blood Requests', style: AppTypography.display)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: -0.2),
              const SizedBox(height: AppSpacing.lg),
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                  style: AppTypography.body,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.search, color: AppColors.textSecondary),
                    hintText: 'Search patient or hospital...',
                    hintStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
                    border: InputBorder.none,
                    suffixIcon: _searchQuery.isNotEmpty 
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  ),
                ),
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      isSelected: _selectedFilter == null,
                      onTap: () => setState(() => _selectedFilter = null),
                    ),
                    ...List.generate(_bloodTypes.length, (i) => Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.sm),
                      child: _FilterChip(
                        label: _bloodTypes[i],
                        isSelected: _selectedFilter == _bloodTypes[i],
                        onTap: () => setState(() => _selectedFilter = _bloodTypes[i]),
                      ).animate().fadeIn(delay: (30 * i).ms),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(bloodRequestsProvider(_limit));
                    await ref.read(bloodRequestsProvider(_limit).future);
                  },
                  color: AppColors.accent,
                  backgroundColor: AppColors.card,
                  child: requestsAsync.when(
                    loading: () => ListView.builder(
                      itemCount: 5,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: const ShimmerCard(),
                      ),
                    ),
                    error: (e, _) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                          const SizedBox(height: AppSpacing.md),
                          Text('Failed to load blood requests', style: AppTypography.body),
                          TextButton(
                            onPressed: () => ref.invalidate(bloodRequestsProvider(_limit)),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    data: (requests) {
                      var filteredRequests = _selectedFilter == null
                          ? requests
                          : requests.where((r) => r.bloodType == _selectedFilter).toList();
                      
                      if (_searchQuery.isNotEmpty) {
                        filteredRequests = filteredRequests.where((r) => 
                          r.receiverName.toLowerCase().contains(_searchQuery) ||
                          r.hospitalName.toLowerCase().contains(_searchQuery)
                        ).toList();
                      }

                      if (filteredRequests.isEmpty) {
                        return ListView(
                          children: [
                            SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(AppSpacing.xl),
                                    decoration: BoxDecoration(
                                      color: AppColors.card.withValues(alpha: 0.5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.search_off_rounded,
                                      size: 80,
                                      color: AppColors.textSecondary.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  Text(
                                    _searchQuery.isNotEmpty 
                                      ? 'No results for "$_searchQuery"'
                                      : (_selectedFilter == null ? 'No requests found' : 'No $_selectedFilter requests'),
                                    style: AppTypography.title.copyWith(color: AppColors.textPrimary),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                                    child: Text(
                                      _searchQuery.isNotEmpty
                                        ? 'Try searching for something else or clearing the search.'
                                        : (_selectedFilter == null
                                            ? 'There are no active blood requests at the moment. Check back later or post a new request if needed.'
                                            : 'There are no active requests for this blood type. Try another filter or check all requests.'),
                                      style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  if (_selectedFilter != null || _searchQuery.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: AppSpacing.md),
                                      child: TextButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _selectedFilter = null;
                                            _searchQuery = '';
                                          });
                                        },
                                        child: const Text('Clear All Filters'),
                                      ),
                                    ),
                                ],
                              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.9, 0.9)),
                            ),
                          ],
                        );
                      }

                      return ListView.builder(
                        itemCount: filteredRequests.length + 1,
                        itemBuilder: (context, index) {
                          if (index == filteredRequests.length) {
                            if (requests.length < _limit) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                              child: Center(
                                child: TextButton(
                                  onPressed: () => setState(() => _limit += 20),
                                  child: Text('Load More', style: AppTypography.label.copyWith(color: AppColors.accent)),
                                ),
                              ),
                            );
                          }
                          
                          final request = filteredRequests[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: _RequestCard(
                              bloodType: request.bloodType,
                              patientName: request.receiverName,
                              hospital: request.hospitalName,
                              location: request.location,
                              units: request.unitsNeeded,
                              isUrgent: request.urgency == Urgency.urgent,
                              pledgedCount: request.pledgedDonors.length,
                              onTap: () => context.push('/blood-request/${request.id}'),
                            ).animate()
                                .fadeIn(delay: (50 * index).ms, duration: 300.ms)
                                .slideX(begin: 0.1),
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
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: isSelected ? AppColors.accent : AppColors.border),
        ),
        child: Text(label, style: AppTypography.label.copyWith(color: isSelected ? Colors.white : AppColors.textPrimary)),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final String bloodType;
  final String patientName;
  final String hospital;
  final String location;
  final int units;
  final bool isUrgent;
  final int pledgedCount;
  final VoidCallback? onTap;

  const _RequestCard({
    required this.bloodType,
    required this.patientName,
    required this.hospital,
    required this.location,
    required this.units,
    required this.isUrgent,
    required this.pledgedCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      isUrgent: isUrgent,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BloodTypeBadge(bloodType: bloodType),
              const SizedBox(width: AppSpacing.sm),
              if (isUrgent) const UrgentBadge(),
              const Spacer(),
              Text('$pledgedCount pledged', style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(patientName, style: AppTypography.title),
          const SizedBox(height: 4),
          Text(hospital, style: AppTypography.body),
          Text(location, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text('$units unit${units > 1 ? 's' : ''} needed', style: AppTypography.caption),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Text('Pledge', style: AppTypography.label.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
