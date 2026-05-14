import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/wellness_icon_tile.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.role = UserRole.user});

  final UserRole role;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isProfessional = widget.role == UserRole.professional;
    final title = isProfessional ? 'Professional Login' : 'Welcome back';
    final subtitle = isProfessional
        ? 'Sign in to manage your sessions and clients.'
        : 'Sign in to continue your wellness journey.';
    final cardTitle =
        isProfessional ? 'Trusted practitioner access' : 'Private login';
    final signupText = isProfessional
        ? 'Don’t have a professional account? Create one'
        : 'Don’t have an account? Create account';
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
                          onPressed: () => context.go('/role'),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.deepGreenText,
                        fontFamily: 'Georgia',
                        fontSize: 38,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subtitle,
                      style: const TextStyle(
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
                                icon: isProfessional
                                    ? AppIcons.verified
                                    : AppIcons.safety,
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
                              Expanded(
                                child: Text(cardTitle,
                                    style: const TextStyle(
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
                            obscureText: !_showPassword,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _login(),
                            decoration: InputDecoration(
                              labelText: 'Password',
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
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => context.go('/forgot-password'),
                              child: const Text('Forgot password?'),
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
                            if (_isProfessionalWebError(_error!)) ...[
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _openWebDashboard,
                                icon: const Icon(Icons.open_in_new_rounded),
                                label: const Text('Open Web Dashboard'),
                              ),
                            ],
                          ],
                          const SizedBox(height: 18),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return AppPrimaryButton(
                                label: auth.loading
                                    ? 'Checking your account...'
                                    : isProfessional
                                        ? 'Professional Login'
                                        : 'Login',
                                icon: isProfessional
                                    ? AppIcons.verified
                                    : AppIcons.safety,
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
                        onPressed: () => context.go(isProfessional
                            ? '/auth/professional/signup'
                            : '/auth/user/signup'),
                        child: Text(signupText),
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
    if (!email.contains('@')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    setState(() => _error = null);
    final auth = context.read<AuthProvider>();
    final success = await auth.loginWithEmail(
      email,
      password: password,
      selectedRole: widget.role,
    );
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

  bool _isProfessionalWebError(String message) {
    return message.toLowerCase().contains('web dashboard') ||
        message.toLowerCase().contains('professional account');
  }

  Future<void> _openWebDashboard() async {
    final uri = Uri.parse('https://psychamx.vercel.app/professional/login');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
