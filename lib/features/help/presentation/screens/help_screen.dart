import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Help & Support', style: AppTypography.display)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: -0.2),
              const SizedBox(height: AppSpacing.xl),
              Text('FAQ', style: AppTypography.title)
                  .animate()
                  .fadeIn(delay: 100.ms),
              const SizedBox(height: AppSpacing.md),
              _FaqItem(
                question: 'How do I register as a donor?',
                answer: 'Download the app, sign up with your phone number, verify your identity with documents, and you\'re ready to donate!',
              ).animate().fadeIn(delay: 150.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _FaqItem(
                question: 'How does blood request work?',
                answer: 'When someone needs blood, they post a request. Compatible donors nearby are notified and can pledge to help.',
              ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _FaqItem(
                question: 'How long does it take to verify my account?',
                answer: 'Verification typically takes 24-48 hours. Our team reviews your documents to ensure safety.',
              ).animate().fadeIn(delay: 250.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _FaqItem(
                question: 'How often can I donate blood?',
                answer: 'You can donate whole blood every 56 days (8 weeks). Platelet donors can give every 7 days.',
              ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _FaqItem(
                question: 'Is my personal information secure?',
                answer: 'Yes! We use Supabase for secure data storage and never share your personal information without consent.',
              ).animate().fadeIn(delay: 350.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.xl),
              Text('Contact Us', style: AppTypography.title)
                  .animate()
                  .fadeIn(delay: 400.ms),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Column(
                  children: [
                    _ContactItem(
                      icon: Icons.email,
                      label: 'Email',
                      value: 'support@bloodconnect.app',
                    ),
                    const Divider(color: AppColors.border),
                    _ContactItem(
                      icon: Icons.phone,
                      label: 'Helpline',
                      value: '+91 98765 43210',
                    ),
                    const Divider(color: AppColors.border),
                    _ContactItem(
                      icon: Icons.location_on,
                      label: 'Address',
                      value: 'INQ Studios, Mumbai, India',
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1),
              const SizedBox(height: AppSpacing.xl),
              Text('Quick Guide', style: AppTypography.title)
                  .animate()
                  .fadeIn(delay: 500.ms),
              const SizedBox(height: AppSpacing.md),
              _GuideItem(
                step: '1',
                title: 'Sign Up',
                description: 'Register with your phone number',
              ).animate().fadeIn(delay: 550.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _GuideItem(
                step: '2',
                title: 'Get Verified',
                description: 'Upload your ID for verification',
              ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _GuideItem(
                step: '3',
                title: 'Stay Available',
                description: 'Toggle availability when ready',
              ).animate().fadeIn(delay: 650.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.md),
              _GuideItem(
                step: '4',
                title: 'Respond',
                description: 'Pledge to help when you see requests',
              ).animate().fadeIn(delay: 700.ms).slideX(begin: 0.1),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.question, style: AppTypography.body),
              ),
              AnimatedRotation(
                turns: _isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
              ),
            ],
          ),
          if (_isExpanded) ...[
            const SizedBox(height: AppSpacing.md),
            Text(widget.answer, style: AppTypography.caption),
          ],
        ],
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 20),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              Text(value, style: AppTypography.body),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  final String step;
  final String title;
  final String description;

  const _GuideItem({
    required this.step,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Center(
              child: Text(step, style: AppTypography.title.copyWith(color: Colors.white)),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.body),
                Text(description, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
