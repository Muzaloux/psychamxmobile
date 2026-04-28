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
import '../../widgets/wellness_icon_tile.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
                          onPressed: () => context.go('/onboarding'),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Create a calm\nprivate space.',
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
                      'Your account connects reflections, mood check-ins, sessions, and community safety.',
                      style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 16,
                          height: 1.45,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 26),
                    FloatingInsightCard(
                      child: Column(
                        children: [
                          WellnessIconTile(
                            icon: AppIcons.heartHands,
                            size: 58,
                            iconSize: 30,
                            tooltip: 'Account care note',
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Your profile is private and linked to moderation only for safety.')),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                                labelText: 'Full name',
                                prefixIcon: Icon(AppIcons.profile)),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon:
                                    Icon(Icons.alternate_email_rounded)),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(Icons.lock_outline_rounded)),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(_error!,
                                style: const TextStyle(
                                    color: AppColors.crisisRed,
                                    fontWeight: FontWeight.w800)),
                          ],
                          const SizedBox(height: 18),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return AppPrimaryButton(
                                label: auth.loading
                                    ? 'Creating your space...'
                                    : 'Create account',
                                icon: AppIcons.care,
                                onPressed: auth.loading ? null : _createAccount,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('I already have an account'),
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

  Future<void> _createAccount() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) {
      setState(() => _error =
          'Use a valid email and a password with at least 6 characters.');
      return;
    }
    final auth = context.read<AuthProvider>();
    final success = await auth.signUp(
      email: email,
      password: password,
      fullName: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      role: UserRole.user,
    );
    if (!mounted) return;
    if (!success) {
      setState(
          () => _error = auth.error ?? 'Could not create this account yet.');
      return;
    }
    context.go('/home');
  }
}
