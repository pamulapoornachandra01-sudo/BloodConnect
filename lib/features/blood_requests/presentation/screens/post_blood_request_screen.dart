import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../providers/blood_request_provider.dart';
import '../../../auth/providers/user_provider.dart';

class PostBloodRequestScreen extends ConsumerStatefulWidget {
  const PostBloodRequestScreen({super.key});

  @override
  ConsumerState<PostBloodRequestScreen> createState() => _PostBloodRequestScreenState();
}

class _PostBloodRequestScreenState extends ConsumerState<PostBloodRequestScreen> {
  final _locationController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedBloodType;
  String _urgency = 'normal';
  int _units = 1;
  String? _errorText;

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  void dispose() {
    _locationController.dispose();
    _hospitalController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (_selectedBloodType == null) {
      setState(() => _errorText = 'Please select a blood type');
      return;
    }
    if (_locationController.text.trim().isEmpty ||
        _hospitalController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      setState(() => _errorText = 'Please fill in all fields');
      return;
    }

    setState(() => _errorText = null);

    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) return;
    
    // We get the current user data to pass the receiverName
    final userAsync = ref.read(userNotifierProvider(currentUserId));
    final userName = userAsync.valueOrNull?.name ?? 'Unknown Patient';

    final result = await ref.read(bloodRequestNotifierProvider.notifier).createRequest(
      receiverId: currentUserId,
      receiverName: userName,
      bloodType: _selectedBloodType!,
      unitsNeeded: _units,
      location: _locationController.text.trim(),
      hospitalName: _hospitalController.text.trim(),
      contactPhone: _phoneController.text.trim(),
      urgency: _urgency,
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Blood request posted successfully!'), backgroundColor: AppColors.success),
      );
      context.pop();
    } else if (mounted) {
      setState(() => _errorText = 'Failed to post request. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestState = ref.watch(bloodRequestNotifierProvider);
    final isLoading = requestState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Post Blood Request', style: AppTypography.title),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Blood Type Required', style: AppTypography.label),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _bloodTypes.map((type) {
                final isSelected = _selectedBloodType == type;
                return GestureDetector(
                  onTap: () => setState(() => _selectedBloodType = type),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.accent : AppColors.card,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: isSelected ? AppColors.accent : AppColors.border),
                      boxShadow: isSelected ? [BoxShadow(color: AppColors.accentGlow, blurRadius: 8)] : null,
                    ),
                    child: Text(type, style: AppTypography.mono.copyWith(color: isSelected ? Colors.white : AppColors.textPrimary)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Units Needed', style: AppTypography.label),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                IconButton(icon: const Icon(Icons.remove_circle_outline, color: AppColors.accent), onPressed: () { if (_units > 1) setState(() => _units--); }),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Text('$_units', style: AppTypography.headline),
                ),
                IconButton(icon: const Icon(Icons.add_circle_outline, color: AppColors.accent), onPressed: () { if (_units < 10) setState(() => _units++); }),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Urgency', style: AppTypography.label),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _UrgencyButton(label: 'Normal', isSelected: _urgency == 'normal', onTap: () => setState(() => _urgency = 'normal'))),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _UrgencyButton(label: 'Urgent', isSelected: _urgency == 'urgent', isUrgent: true, onTap: () => setState(() => _urgency = 'urgent'))),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            GlassCard(
              child: Column(
                children: [
                  CustomTextField(label: 'Location / Area', controller: _locationController),
                  const SizedBox(height: AppSpacing.lg),
                  CustomTextField(label: 'Hospital Name', controller: _hospitalController),
                  const SizedBox(height: AppSpacing.lg),
                  CustomTextField(label: 'Contact Phone', controller: _phoneController, keyboardType: TextInputType.phone),
                ],
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(_errorText!, style: AppTypography.caption.copyWith(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpacing.xl),
            CustomButton(text: 'Post Request', isLoading: isLoading, onPressed: _submitRequest),
          ],
        ),
      ),
    );
  }
}

class _UrgencyButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isUrgent;
  final VoidCallback onTap;

  const _UrgencyButton({required this.label, required this.isSelected, this.isUrgent = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = isUrgent ? AppColors.accent : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? (isUrgent ? AppColors.accent : AppColors.surface) : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: isSelected ? color : AppColors.border),
        ),
        child: Center(child: Text(label, style: AppTypography.body.copyWith(color: isSelected && isUrgent ? Colors.white : AppColors.textPrimary))),
      ),
    );
  }
}
