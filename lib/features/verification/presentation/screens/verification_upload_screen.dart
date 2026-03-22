import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/providers/user_provider.dart';

class VerificationUploadScreen extends ConsumerStatefulWidget {
  const VerificationUploadScreen({super.key});
  @override
  ConsumerState<VerificationUploadScreen> createState() => _VerificationUploadScreenState();
}

class _VerificationUploadScreenState extends ConsumerState<VerificationUploadScreen> {
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  String? _selectedBloodType;
  XFile? _idImage;
  XFile? _selfieImage;
  bool _isLoading = false;
  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  Future<void> _pickImage(bool isSelfie) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // Mobile optimization: compress images before upload
    );
    if (image != null) {
      setState(() {
        if (isSelfie) {
          _selfieImage = image;
        } else {
          _idImage = image;
        }
      });
    }
  }

  void _submit() async {
    if (_nameController.text.isEmpty || _selectedBloodType == null || _idImage == null || _selfieImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    final uid = ref.read(currentUserIdProvider);
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User session not found. Please log in again.')));
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final userNotifier = ref.read(userNotifierProvider(uid).notifier);
      await userNotifier.submitVerification(
        name: _nameController.text.trim(),
        bloodType: _selectedBloodType!,
        idImage: File(_idImage!.path),
        selfieImage: File(_selfieImage!.path),
      );
      
      if (mounted) {
        context.go(AppRoutes.verificationPending);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Verification', style: AppTypography.title),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Personal Information', style: AppTypography.title),
                  const SizedBox(height: AppSpacing.md),
                  _buildTextField('Full Name (as on ID)', _nameController),
                  const SizedBox(height: AppSpacing.md),
                  _buildTextField('Date of Birth', _dobController),
                  const SizedBox(height: AppSpacing.md),
                  Text('Blood Type', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.sm),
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
                            color: isSelected ? AppColors.accent : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Border.all(color: isSelected ? AppColors.accent : AppColors.border),
                          ),
                          child: Text(type, style: AppTypography.mono.copyWith(color: isSelected ? Colors.white : AppColors.textPrimary)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Documents', style: AppTypography.title),
                  const SizedBox(height: AppSpacing.md),
                  _buildUploadField('Government ID *', 'Aadhar, PAN, or Passport', _idImage, () => _pickImage(false)),
                  const SizedBox(height: AppSpacing.md),
                  _buildUploadField('Selfie with ID *', 'Hold your ID next to your face', _selfieImage, () => _pickImage(true)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(text: 'Submit for Verification', isLoading: _isLoading, onPressed: _submit),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: AppTypography.body,
          cursorColor: AppColors.accent,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.accent, width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadField(String label, String hint, XFile? file, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: file != null ? AppColors.success : AppColors.border),
            ),
            child: Row(
              children: [
                Icon(file != null ? Icons.check_circle : Icons.upload_file, color: file != null ? AppColors.success : AppColors.unselected),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(file != null ? file.name : 'Tap to upload', style: AppTypography.body.copyWith(color: file != null ? AppColors.textPrimary : AppColors.textSecondary)),
                      Text(hint, style: AppTypography.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
