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

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.role = UserRole.user});

  final UserRole role;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _specialtyController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isProfessional = widget.role == UserRole.professional;
    final title = isProfessional
        ? 'Create professional\naccount.'
        : 'Create a calm\nprivate space.';
    final subtitle = isProfessional
        ? 'Your account connects to verification and session management on the web dashboard.'
        : 'Your account connects reflections, mood check-ins, sessions, and community safety.';
    final loginRoute =
        isProfessional ? '/auth/professional/login' : '/auth/user/login';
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
                            obscureText: !_showPassword,
                            textInputAction: TextInputAction.next,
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
                                )),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmPasswordController,
                            obscureText: !_showConfirmPassword,
                            textInputAction: isProfessional
                                ? TextInputAction.next
                                : TextInputAction.done,
                            decoration: InputDecoration(
                                labelText: 'Confirm password',
                                prefixIcon:
                                    const Icon(Icons.lock_reset_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _showConfirmPassword
                                      ? 'Hide password'
                                      : 'Show password',
                                  onPressed: () => setState(() =>
                                      _showConfirmPassword =
                                          !_showConfirmPassword),
                                  icon: Icon(_showConfirmPassword
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded),
                                )),
                          ),
                          if (isProfessional) ...[
                            const SizedBox(height: 12),
                            TextField(
                              controller: _specialtyController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Professional specialty',
                                prefixIcon: Icon(AppIcons.support),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Phone number',
                                prefixIcon: Icon(Icons.phone_rounded),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _locationController,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Location',
                                prefixIcon: Icon(Icons.place_rounded),
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(_error!,
                                style: const TextStyle(
                                    color: AppColors.crisisRed,
                                    fontWeight: FontWeight.w800)),
                          ],
                          if (_success != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                _success!,
                                style: const TextStyle(
                                  color: AppColors.deepGreenText,
                                  fontWeight: FontWeight.w800,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _openWebDashboard,
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: const Text('Open Web Dashboard'),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return AppPrimaryButton(
                                label: auth.loading
                                    ? 'Creating your space...'
                                    : isProfessional
                                        ? 'Create professional account'
                                        : 'Create account',
                                icon: isProfessional
                                    ? AppIcons.verified
                                    : AppIcons.care,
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
                        onPressed: () => context.go(loginRoute),
                        child: Text(isProfessional
                            ? 'I already have a professional account'
                            : 'I already have an account'),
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
    final confirmPassword = _confirmPasswordController.text;
    final isProfessional = widget.role == UserRole.professional;
    final name = _nameController.text.trim();
    final specialty = _specialtyController.text.trim();
    final phone = _phoneController.text.trim();
    final location = _locationController.text.trim();

    if (!email.contains('@') || password.length < 6) {
      setState(() => _error =
          'Use a valid email and a password with at least 6 characters.');
      return;
    }
    if (name.isEmpty) {
      setState(() => _error = 'Please add your full name.');
      return;
    }
    if (password != confirmPassword) {
      setState(() => _error = 'Passwords do not match yet.');
      return;
    }
    if (isProfessional && specialty.isEmpty) {
      setState(() => _error = 'Please add your professional specialty.');
      return;
    }
    setState(() {
      _error = null;
      _success = null;
    });
    final auth = context.read<AuthProvider>();
    final success = await auth.signUp(
      email: email,
      password: password,
      fullName: name,
      role: widget.role,
      specialty: isProfessional ? specialty : null,
      phone: phone.isEmpty ? null : phone,
      location: isProfessional && location.isNotEmpty ? location : null,
    );
    if (!mounted) return;
    if (!success) {
      setState(
          () => _error = auth.error ?? 'Could not create this account yet.');
      return;
    }
    if (isProfessional) {
      setState(() {
        _error = null;
        _success = auth.error ??
            'Your professional account has been created. Please complete verification before appearing to users.';
      });
      return;
    }
    context.go('/home');
  }

  Future<void> _openWebDashboard() async {
    final uri = Uri.parse('https://psychamx.vercel.app/professional/login');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
