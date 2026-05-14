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

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirm = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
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
                          tooltip: 'Close',
                          onPressed: () => context.go('/auth/user/login'),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Choose a new\npassword.',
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
                      'Use a password with at least 6 characters. Keep it private and easy for you to remember.',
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
                        children: [
                          TextField(
                            controller: _passwordController,
                            obscureText: !_showPassword,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'New password',
                              prefixIcon:
                                  const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _showPassword
                                    ? 'Hide password'
                                    : 'Show password',
                                onPressed: () => setState(
                                    () => _showPassword = !_showPassword),
                                icon: Icon(_showPassword
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmController,
                            obscureText: !_showConfirm,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _savePassword(),
                            decoration: InputDecoration(
                              labelText: 'Confirm new password',
                              prefixIcon: const Icon(Icons.lock_reset_rounded),
                              suffixIcon: IconButton(
                                tooltip: _showConfirm
                                    ? 'Hide password'
                                    : 'Show password',
                                onPressed: () => setState(
                                    () => _showConfirm = !_showConfirm),
                                icon: Icon(_showConfirm
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded),
                              ),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            _ResetMessage(message: _error!, isError: true),
                          ],
                          if (_success != null) ...[
                            const SizedBox(height: 12),
                            _ResetMessage(message: _success!, isError: false),
                          ],
                          const SizedBox(height: 18),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return AppPrimaryButton(
                                label: auth.loading
                                    ? 'Saving password...'
                                    : 'Save New Password',
                                icon: AppIcons.success,
                                onPressed: auth.loading ? null : _savePassword,
                              );
                            },
                          ),
                        ],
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

  Future<void> _savePassword() async {
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    if (password.length < 6) {
      setState(() {
        _error = 'Use a password with at least 6 characters.';
        _success = null;
      });
      return;
    }
    if (password != confirm) {
      setState(() {
        _error = 'Passwords do not match yet.';
        _success = null;
      });
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.updatePassword(password);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _error = auth.error ??
            'Open the reset link from your email on this device, then try again.';
        _success = null;
      });
      return;
    }
    setState(() {
      _error = null;
      _success = 'Your password has been updated.';
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (mounted) context.go('/home');
  }
}

class _ResetMessage extends StatelessWidget {
  const _ResetMessage({required this.message, required this.isError});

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
