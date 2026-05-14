import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  String? _error;
  String? _success;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      resizeForKeyboard: true,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                24,
                18,
                24,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 42),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandMark(
                            width: 76, height: 76, fit: BoxFit.contain),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => context.go('/auth/user/login'),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Reset your\npassword.',
                      style: TextStyle(
                        color: AppColors.deepGreenText,
                        fontFamily: 'Georgia',
                        fontSize: 38,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Enter your email and we will send you a secure link to choose a new password.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 26),
                    FloatingInsightCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _sendResetEmail(),
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            _AuthMessage(message: _error!, isError: true),
                          ],
                          if (_success != null) ...[
                            const SizedBox(height: 12),
                            _AuthMessage(message: _success!, isError: false),
                          ],
                          const SizedBox(height: 18),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return AppPrimaryButton(
                                label: auth.loading
                                    ? 'Sending reset link...'
                                    : 'Send Reset Link',
                                icon: AppIcons.safety,
                                onPressed:
                                    auth.loading ? null : _sendResetEmail,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go('/auth/user/login'),
                        child: const Text('Back to login'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendResetEmail() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(() {
        _error = 'Enter a valid email address.';
        _success = null;
      });
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendPasswordResetEmail(email);
    if (!mounted) return;
    setState(() {
      _error = ok ? null : auth.error ?? 'Please try again in a moment.';
      _success = ok
          ? 'Check your email for a secure reset link. Open it on this device to continue.'
          : null;
    });
  }
}

class _AuthMessage extends StatelessWidget {
  const _AuthMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isError ? AppColors.crisisRed : AppColors.primary)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: (isError ? AppColors.crisisRed : AppColors.primary)
              .withValues(alpha: 0.22),
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: isError ? AppColors.crisisRed : AppColors.deepGreenText,
          fontWeight: FontWeight.w800,
          height: 1.35,
        ),
      ),
    );
  }
}
