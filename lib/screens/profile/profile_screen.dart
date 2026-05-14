import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_icons.dart';
import '../../core/errors/friendly_error.dart';
import '../../core/theme/app_colors.dart';
import '../../models/profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/mood_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/profile_service.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = const ProfileService();
  Profile? _profile;
  bool _loading = true;
  bool _drawerOpen = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final ok = await auth.refreshProfile();
      final profile = auth.profile;
      if (!ok || profile == null) {
        throw StateError(auth.error ?? 'Please sign in before continuing.');
      }
      if (mounted) setState(() => _profile = profile);
    } catch (error) {
      if (mounted) setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final moods = context.watch<MoodProvider>().history;
    final sessions = context.watch<BookingProvider>().sessions.length;
    final authProfile = context.watch<AuthProvider>().profile;
    final profile = authProfile ?? _profile;

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leadingWidth: 102,
        leading: Row(
          children: [
            const PsychamBackButton(fallbackLocation: '/home'),
            IconButton(
              tooltip: 'Menu',
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => setState(() => _drawerOpen = true),
            ),
          ],
        ),
      ),
      child: Stack(
        children: [
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _loading = true;
                          _error = null;
                        });
                        _load();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (profile == null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'We couldn’t load this right now. Please try again.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 118),
              children: [
                _ProfileHero(profile: profile, onEdit: _editProfile),
                const SizedBox(height: 18),
                FloatingInsightCard(
                  child: Column(
                    children: [
                      _InfoRow(
                          label: 'Email',
                          value: profile.email,
                          icon: Icons.alternate_email_rounded),
                      _InfoRow(
                          label: 'Phone',
                          value: profile.phone == null || profile.phone!.isEmpty
                              ? 'Not added yet'
                              : profile.phone!,
                          icon: Icons.phone_rounded),
                      _InfoRow(
                        label: 'Verified',
                        value: profile.isVerified
                            ? 'Account verified'
                            : 'Not verified yet',
                        icon: profile.isVerified
                            ? AppIcons.verified
                            : Icons.verified_outlined,
                      ),
                      _InfoRow(
                        label: 'Joined',
                        value: profile.createdAt == null
                            ? 'Recently'
                            : DateFormat('MMM d, yyyy')
                                .format(profile.createdAt!),
                        icon: Icons.calendar_month_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                        child: _MetricCard(
                            label: 'Mood logs',
                            value: '${moods.length}',
                            icon: AppIcons.calm)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _MetricCard(
                            label: 'Sessions',
                            value: '$sessions',
                            icon: AppIcons.session)),
                  ],
                ),
              ],
            ),
          if (_drawerOpen)
            _ProfileDrawer(
              profile: profile,
              onClose: () => setState(() => _drawerOpen = false),
              onEdit: () {
                setState(() => _drawerOpen = false);
                _editProfile();
              },
              onVerified: () => _showInfo(
                  'Account Verified',
                  profile?.isVerified == true
                      ? 'Your account helps keep PSYCHAM safe.'
                      : 'Your account helps keep PSYCHAM safe.\n\nVerify Account'),
              onSettings: () => _showSettings(),
              onAbout: () => _showInfo('About PSYCHAM',
                  'PSYCHAM is a safe mental health support platform built to help users reflect, connect, and access professional support.'),
              onHotline: () => _showHotline(),
              onShare: _shareApp,
              onSignOut: _signOut,
            ),
        ],
      ),
    );
  }

  Future<void> _editProfile() async {
    final profile = context.read<AuthProvider>().profile ?? _profile;
    if (profile == null) return;
    final updated = await showModalBottomSheet<Profile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _EditProfileModal(profile: profile, service: _service),
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
      context.read<AuthProvider>().updateProfile(updated);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')));
    }
  }

  void _showInfo(String title, String message) {
    setState(() => _drawerOpen = false);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
    );
  }

  void _showSettings() {
    setState(() => _drawerOpen = false);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _SettingsModal(),
    );
  }

  void _showHotline() {
    setState(() => _drawerOpen = false);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You are not alone',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const Text(
                'Emergency contact and mental health support contacts will be configurable from backend settings.'),
            const SizedBox(height: 16),
            AppPrimaryButton(
                label: 'Talk to a Professional',
                icon: AppIcons.support,
                onPressed: () => context.go('/professionals')),
          ],
        ),
      ),
    );
  }

  Future<void> _shareApp() async {
    setState(() => _drawerOpen = false);
    const link = 'https://psychamx.vercel.app';
    try {
      await Share.share('Join me on PSYCHAM: $link');
    } catch (_) {
      await Clipboard.setData(const ClipboardData(text: link));
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('App link copied')));
      }
    }
  }

  Future<void> _signOut() async {
    setState(() => _drawerOpen = false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sign Out')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AuthProvider>().signOut();
    if (mounted) context.go('/login');
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile, required this.onEdit});

  final Profile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FloatingInsightCard(
      child: Column(
        children: [
          _ProfileAvatar(avatarUrl: profile.avatarUrl, size: 96),
          const SizedBox(height: 14),
          Text(_displayName(profile),
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
              profile.fullName?.trim().isNotEmpty == true
                  ? profile.fullName!
                  : profile.email,
              style: TextStyle(
                  color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          AppPrimaryButton(
              label: 'Edit Profile Info',
              icon: Icons.edit_rounded,
              onPressed: onEdit),
        ],
      ),
    );
  }

  String _displayName(Profile profile) {
    if (profile.nickname?.trim().isNotEmpty == true) {
      return profile.nickname!.trim();
    }
    if (profile.fullName?.trim().isNotEmpty == true) {
      return profile.fullName!.trim();
    }
    return profile.email.split('@').first;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
          backgroundColor:
              dark ? AppColors.darkElevated : AppColors.mintGreenExact,
          child: Icon(icon,
              color:
                  dark ? AppColors.darkPrimaryGreen : AppColors.primaryGreen)),
      title: Text(label,
          style: TextStyle(
              color: dark ? AppColors.darkMutedText : AppColors.textMuted,
              fontWeight: FontWeight.w700)),
      subtitle: Text(value,
          style: TextStyle(
              color: dark ? AppColors.darkCreamText : AppColors.deepGreenText,
              fontWeight: FontWeight.w900)),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.avatarUrl, required this.size});

  final String? avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl?.trim();
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.mintGreenExact,
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null || url.isEmpty
          ? _DefaultAvatarIcon(size: size)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _DefaultAvatarIcon(size: size),
            ),
    );
  }
}

class _DefaultAvatarIcon extends StatelessWidget {
  const _DefaultAvatarIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      AppIcons.profile,
      size: size * 0.5,
      color: AppColors.primaryGreen,
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FloatingInsightCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon,
              color:
                  dark ? AppColors.darkPrimaryGreen : AppColors.primaryGreen),
          const SizedBox(height: 8),
          Text(value,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ProfileDrawer extends StatelessWidget {
  const _ProfileDrawer({
    required this.profile,
    required this.onClose,
    required this.onEdit,
    required this.onVerified,
    required this.onSettings,
    required this.onAbout,
    required this.onHotline,
    required this.onShare,
    required this.onSignOut,
  });

  final Profile? profile;
  final VoidCallback onClose;
  final VoidCallback onEdit;
  final VoidCallback onVerified;
  final VoidCallback onSettings;
  final VoidCallback onAbout;
  final VoidCallback onHotline;
  final VoidCallback onShare;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: Container(color: Colors.black.withValues(alpha: 0.18)),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          top: 0,
          bottom: 0,
          left: 0,
          width: MediaQuery.sizeOf(context).width * 0.78,
          child: SafeArea(
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: dark ? AppColors.darkSurface : AppColors.lightCream,
                borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(34),
                    bottomRight: Radius.circular(34)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                          backgroundColor: dark
                              ? AppColors.darkElevated
                              : AppColors.mintGreenExact,
                          child: Icon(AppIcons.profile,
                              color: dark
                                  ? AppColors.darkPrimaryGreen
                                  : AppColors.primaryGreen)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(_drawerName(profile),
                              style: TextStyle(
                                  color: dark
                                      ? AppColors.darkCreamText
                                      : AppColors.deepGreenText,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900))),
                      IconButton(
                          onPressed: onClose,
                          icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _DrawerItem(
                      icon: Icons.edit_rounded,
                      label: 'Edit Profile Info',
                      onTap: onEdit),
                  _DrawerItem(
                      icon: AppIcons.verified,
                      label: 'Account Verified',
                      onTap: onVerified),
                  _DrawerItem(
                      icon: Icons.settings_rounded,
                      label: 'Settings',
                      onTap: onSettings),
                  _DrawerItem(
                      icon: Icons.info_rounded, label: 'About', onTap: onAbout),
                  _DrawerItem(
                      icon: Icons.support_agent_rounded,
                      label: 'Hotline Contact',
                      onTap: onHotline),
                  _DrawerItem(
                      icon: Icons.ios_share_rounded,
                      label: 'Share the App',
                      onTap: onShare),
                  const Spacer(),
                  _DrawerItem(
                      icon: Icons.logout_rounded,
                      label: 'Sign Out',
                      onTap: onSignOut,
                      danger: true),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _drawerName(Profile? profile) {
  if (profile == null) return 'PSYCHAM';
  if (profile.nickname?.trim().isNotEmpty == true) {
    return profile.nickname!.trim();
  }
  if (profile.fullName?.trim().isNotEmpty == true) {
    return profile.fullName!.trim();
  }
  return profile.email.split('@').first;
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? AppColors.darkCreamText : AppColors.deepGreenText;
    final tileColor = dark
        ? AppColors.darkElevated.withValues(alpha: 0.86)
        : Colors.white.withValues(alpha: 0.72);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        tileColor: tileColor,
        leading: Icon(icon,
            color: danger
                ? (dark ? AppColors.darkCrisisRed : AppColors.crisisRed)
                : (dark ? AppColors.darkPrimaryGreen : AppColors.primaryGreen)),
        title: Text(label,
            style: TextStyle(
                fontWeight: FontWeight.w900,
                color: danger
                    ? (dark ? AppColors.darkCrisisRed : AppColors.crisisRed)
                    : textColor)),
      ),
    );
  }
}

class _EditProfileModal extends StatefulWidget {
  const _EditProfileModal({required this.profile, required this.service});

  final Profile profile;
  final ProfileService service;

  @override
  State<_EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<_EditProfileModal> {
  late final TextEditingController _nickname;
  late final TextEditingController _phone;
  File? _avatar;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nickname = TextEditingController(text: widget.profile.nickname ?? '');
    _phone = TextEditingController(text: widget.profile.phone ?? '');
  }

  @override
  void dispose() {
    _nickname.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            22, 8, 22, 22 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Edit Profile Info',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pickAvatar,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  _EditableAvatarPreview(
                    file: _avatar,
                    avatarUrl: widget.profile.avatarUrl,
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.lightCream, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        color: AppColors.lightCream, size: 17),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'JPG, PNG, or WEBP. Maximum 5MB.',
              style: TextStyle(
                  color: AppColors.textMuted, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
                controller: _nickname,
                decoration: const InputDecoration(labelText: 'Nickname')),
            const SizedBox(height: 10),
            TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number')),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(
                      color: AppColors.crisisRed, fontWeight: FontWeight.w800)),
            ],
            const SizedBox(height: 16),
            AppPrimaryButton(
                label: _saving ? 'Saving...' : 'Save changes',
                icon: AppIcons.success,
                onPressed: _saving ? null : _save),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final file = File(image.path);
    final extension = image.path.split('.').last.toLowerCase();
    if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      setState(() => _error = 'Please choose a JPG, PNG, or WEBP image.');
      return;
    }
    if (await file.length() > 5 * 1024 * 1024) {
      setState(() => _error = 'Image must be less than 5MB.');
      return;
    }
    setState(() {
      _avatar = file;
      _error = null;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final updated = await widget.service.updateProfile(
        nickname: _nickname.text.trim().isEmpty
            ? widget.profile.email.split('@').first
            : _nickname.text.trim(),
        phone: _phone.text.trim(),
        avatarFile: _avatar,
      );
      if (mounted) Navigator.of(context).pop(updated);
    } catch (error) {
      setState(() => _error = friendlyError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _EditableAvatarPreview extends StatelessWidget {
  const _EditableAvatarPreview({required this.file, required this.avatarUrl});

  final File? file;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    const size = 88.0;
    final url = avatarUrl?.trim();
    Widget child;
    if (file != null) {
      child = Image.file(file!, fit: BoxFit.cover);
    } else if (url != null && url.isNotEmpty) {
      child = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const _DefaultAvatarIcon(size: size),
      );
    } else {
      child = const _DefaultAvatarIcon(size: size);
    }

    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.mintGreenExact,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _SettingsModal extends StatefulWidget {
  const _SettingsModal();

  @override
  State<_SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<_SettingsModal> {
  bool notifications = true;
  String language = 'English';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Settings',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
          SwitchListTile(
              value: notifications,
              onChanged: (value) => setState(() => notifications = value),
              title: const Text('Notifications')),
          const SizedBox(height: 12),
          Consumer<SettingsProvider>(
            builder: (context, settings, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Appearance',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                          value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                      ButtonSegment(
                          value: ThemeMode.system, label: Text('System')),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) {
                      final mode = selection.first;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) {
                          context.read<SettingsProvider>().setThemeMode(mode);
                        }
                      });
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: language,
            items: const ['English', 'French']
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) => setState(() => language = value ?? 'English'),
            decoration: const InputDecoration(labelText: 'Language'),
          ),
          const SizedBox(height: 12),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(AppIcons.safety),
            title: Text('Privacy preference'),
            subtitle:
                Text('More privacy controls will connect to backend settings.'),
          ),
        ],
      ),
    );
  }
}
