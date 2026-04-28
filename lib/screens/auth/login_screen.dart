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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'demo@psycham.app');
  final _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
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
                      'Welcome back\nto your safe space.',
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
                      'Sign in gently. Your reflections and support space stay private.',
                      style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 16,
                          height: 1.45,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 26),
                    FloatingInsightCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              WellnessIconTile(
                                icon: AppIcons.safety,
                                size: 48,
                                iconSize: 25,
                                tooltip: 'Private login note',
                                onTap: () =>
                                    ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Your public identity stays private inside PSYCHAM.')),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text('Private login',
                                    style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w900)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _login(),
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.crisisRed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                    color: AppColors.crisisRed
                                        .withValues(alpha: 0.22)),
                              ),
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                    color: AppColors.crisisRed,
                                    fontWeight: FontWeight.w800,
                                    height: 1.35),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return AppPrimaryButton(
                                label: auth.loading
                                    ? 'Opening your space...'
                                    : 'Enter safely',
                                icon: AppIcons.safety,
                                onPressed: auth.loading ? null : _login,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go('/signup'),
                        child: const Text('Create a private account'),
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

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty) {
      setState(() => _error = 'Enter your email to continue.');
      return;
    }
    final auth = context.read<AuthProvider>();
    final success = await auth.loginWithEmail(email, password: password);
    if (!mounted) return;

    if (!success) {
      setState(() {
        _error = auth.error ??
            'Your account has been suspended due to repeated community safety violations.';
      });
      return;
    }

    setState(() => _error = null);
    context.go('/home');
  }
}
