import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../features/auth/providers/user_provider.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController();
  String? _selectedBloodType;
  bool _isAvailable = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  File? _imageFile;
  String? _photoUrl;

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<String?> _uploadImage(String uid) async {
    if (_imageFile == null) return _photoUrl;

    try {
      final supabase = Supabase.instance.client;
      final path = 'profile_photos/$uid.jpg';
      
      await supabase.storage.from('profile_photos').upload(
        path, 
        _imageFile!, 
        fileOptions: const FileOptions(upsert: true),
      );
      
      return supabase.storage.from('profile_photos').getPublicUrl(path);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _saveChanges() async {
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) return;

    setState(() => _isLoading = true);

    try {
      final photoUrl = await _uploadImage(currentUserId);
      final userNotifier = ref.read(userNotifierProvider(currentUserId).notifier);
      await userNotifier.updateUser(
        name: _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : null,
        bloodType: _selectedBloodType,
        isAvailable: _isAvailable,
        photoUrl: photoUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated successfully'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(currentUserIdProvider);
    
    if (currentUserId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    final userAsync = ref.watch(userNotifierProvider(currentUserId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text('Edit Profile', style: AppTypography.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.body)),
        data: (user) {
          if (user != null && !_isInitialized) {
            _nameController.text = user.name ?? '';
            _selectedBloodType = user.bloodType;
            _isAvailable = user.isAvailable;
            _photoUrl = user.photoUrl;
            _isInitialized = true;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.fromBorderSide(BorderSide(color: AppColors.accent, width: 3)),
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.card,
                            backgroundImage: _imageFile != null
                                ? FileImage(_imageFile!)
                                : (_photoUrl != null ? NetworkImage(_photoUrl!) : null) as ImageProvider?,
                            child: _imageFile == null && _photoUrl == null
                                ? const Icon(Icons.person, size: 50, color: AppColors.textSecondary)
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.9, 0.9)),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                GlassCard(
                  child: Column(
                    children: [
                      CustomTextField(label: 'Full Name', controller: _nameController),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Blood Type', style: AppTypography.label),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: _bloodTypes.map((type) {
                          final isSelected = _selectedBloodType == type;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedBloodType = type),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.accent : AppColors.surface,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                                border: Border.all(color: isSelected ? AppColors.accent : AppColors.border),
                                boxShadow: isSelected
                                    ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 8)]
                                    : null,
                              ),
                              child: Text(
                                type,
                                style: AppTypography.mono.copyWith(
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Available for Donation', style: AppTypography.body),
                            const SizedBox(height: 4),
                            Text(
                              _isAvailable ? 'You are available' : 'You are unavailable',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isAvailable,
                        onChanged: (v) => setState(() => _isAvailable = v),
                        activeThumbColor: AppColors.success,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  text: _isLoading ? 'Saving...' : 'Save Changes',
                  onPressed: _isLoading ? null : _saveChanges,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
