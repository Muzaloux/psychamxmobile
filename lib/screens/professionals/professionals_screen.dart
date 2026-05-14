import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/errors/friendly_error.dart';
import '../../models/professional.dart';
import '../../services/supabase_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/professional_card.dart';
import 'mock_professionals.dart';

class ProfessionalsScreen extends StatefulWidget {
  const ProfessionalsScreen({super.key});

  @override
  State<ProfessionalsScreen> createState() => _ProfessionalsScreenState();
}

class _ProfessionalsScreenState extends State<ProfessionalsScreen> {
  final _supabase = const SupabaseService();
  final _search = TextEditingController();
  late Future<List<Professional>> _professionalsFuture;
  String? _service;
  String? _gender;
  String? _price;
  String? _language;
  bool _showDebugMocks = false;

  static const services = [
    'Clinical Psychologist',
    'Psychologist',
    'Psychiatrist',
    'Therapist',
    'Counsellor',
    'Family Therapist',
    'Trauma Specialist',
    'Addiction Specialist',
    'Youth Counsellor',
    'Marriage Counsellor',
    'Faith-based Counsellor',
    'Wellness Coach',
    'Social Worker',
    'Mental Health Nurse',
  ];
  static const genders = ['Male', 'Female', 'Prefer not to say'];
  static const prices = [
    'Under 5,000 FCFA',
    '5,000 – 10,000 FCFA',
    '10,000 – 20,000 FCFA',
    'Premium Sessions'
  ];
  static const languages = [
    'English',
    'French',
    'Pidgin',
    'Ewondo',
    'Duala',
    'Fulfulde',
    'Bassa',
    'Bamileke',
    'Hausa',
    'Arabic',
    'Kom',
    'Meta',
    'Other local languages'
  ];

  @override
  void initState() {
    super.initState();
    _professionalsFuture = _loadProfessionals();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Care')),
      child: FutureBuilder<List<Professional>>(
        future: _professionalsFuture,
        builder: (context, snapshot) {
          final loading = snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;
          final hasError = snapshot.hasError;
          final allProfessionals =
              _showDebugMocks ? mockProfessionals : snapshot.data ?? [];
          final professionals = _filter(allProfessionals);
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 170),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _Header(
                    onChanged: () => setState(() {}),
                    search: _search,
                    service: _service,
                    gender: _gender,
                    price: _price,
                    language: _language,
                    onOpenFilters: _showFilters,
                    onService: (v) => setState(() => _service = v),
                    onGender: (v) => setState(() => _gender = v),
                    onPrice: (v) => setState(() => _price = v),
                    onLanguage: (v) => setState(() => _language = v));
              }
              if (loading) return const _LoadingProfessionals();
              if (hasError) {
                return _CareErrorState(
                  message: friendlyError(snapshot.error,
                      fallback:
                          'We couldn’t load this right now. Please try again.'),
                  onRetry: _reloadProfessionals,
                );
              }
              if (allProfessionals.isEmpty) {
                return _NoProfessionalsState(
                  onAiSupport: () => context.go('/chat'),
                  onReflections: () => context.go('/feed'),
                  showDebugMocks: kDebugMode,
                  debugMocksEnabled: _showDebugMocks,
                  onToggleDebugMocks: () =>
                      setState(() => _showDebugMocks = !_showDebugMocks),
                );
              }
              if (professionals.isEmpty) {
                return _NoFilteredProfessionalsState(onClear: () {
                  setState(() {
                    _search.clear();
                    _service = null;
                    _gender = null;
                    _price = null;
                    _language = null;
                  });
                });
              }
              final professional = professionals[index - 1];
              return ProfessionalCard(
                professional: professional,
                onViewProfile: () =>
                    context.go('/professionals/${professional.id}'),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemCount: loading ||
                    hasError ||
                    allProfessionals.isEmpty ||
                    professionals.isEmpty
                ? 2
                : professionals.length + 1,
          );
        },
      ),
    );
  }

  Future<List<Professional>> _loadProfessionals() {
    if (_supabase.isConfigured) return _supabase.listVerifiedProfessionals();
    return Future.value(kDebugMode ? mockProfessionals : const []);
  }

  void _reloadProfessionals() {
    setState(() {
      _showDebugMocks = false;
      _professionalsFuture = _loadProfessionals();
    });
  }

  Future<void> _showFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void update(VoidCallback fn) {
              setModalState(fn);
              if (mounted) setState(() {});
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                8,
                22,
                28 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter support',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(
                      'Choose what would make this support feel easier to trust.',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkMutedText
                            : AppColors.textMuted,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Drop(
                        value: _service,
                        hint: 'Service',
                        items: services,
                        onChanged: (value) => update(() => _service = value)),
                    const SizedBox(height: 12),
                    _Drop(
                        value: _gender,
                        hint: 'Gender',
                        items: genders,
                        onChanged: (value) => update(() => _gender = value)),
                    const SizedBox(height: 12),
                    _Drop(
                        value: _price,
                        hint: 'Amount',
                        items: prices,
                        onChanged: (value) => update(() => _price = value)),
                    const SizedBox(height: 12),
                    _Drop(
                        value: _language,
                        hint: 'Language spoken',
                        items: languages,
                        onChanged: (value) => update(() => _language = value)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => update(() {
                              _service = null;
                              _gender = null;
                              _price = null;
                              _language = null;
                            }),
                            child: const Text('Clear'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Professional> _filter(List<Professional> professionals) {
    return professionals.where((professional) {
      final query = _search.text.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty || professional.name.toLowerCase().contains(query);
      final matchesService =
          _service == null || professional.specialty == _service;
      final matchesGender = _gender == null || professional.gender == _gender;
      final matchesLanguage = _language == null ||
          professional.language
              .toLowerCase()
              .contains(_language!.toLowerCase());
      final matchesPrice = switch (_price) {
        'Under 5,000 FCFA' => professional.priceFcfa < 5000,
        '5,000 – 10,000 FCFA' =>
          professional.priceFcfa >= 5000 && professional.priceFcfa <= 10000,
        '10,000 – 20,000 FCFA' =>
          professional.priceFcfa > 10000 && professional.priceFcfa <= 20000,
        'Premium Sessions' => professional.priceFcfa > 20000,
        _ => true,
      };
      return matchesSearch &&
          matchesService &&
          matchesGender &&
          matchesLanguage &&
          matchesPrice;
    }).toList();
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.search,
      required this.onChanged,
      required this.service,
      required this.gender,
      required this.price,
      required this.language,
      required this.onOpenFilters,
      required this.onService,
      required this.onGender,
      required this.onPrice,
      required this.onLanguage});

  final TextEditingController search;
  final VoidCallback onChanged;
  final String? service;
  final String? gender;
  final String? price;
  final String? language;
  final VoidCallback onOpenFilters;
  final ValueChanged<String?> onService;
  final ValueChanged<String?> onGender;
  final ValueChanged<String?> onPrice;
  final ValueChanged<String?> onLanguage;

  @override
  Widget build(BuildContext context) {
    final activeFilterCount = [
      service,
      gender,
      price,
      language,
    ].whereType<String>().length;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Talk to someone who understands',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w900, height: 1.12)),
      const SizedBox(height: 8),
      Text(
          'When you want more than a check-in, verified professionals are here as a calm next step.',
          style: TextStyle(
              color: dark ? AppColors.darkMutedText : AppColors.textMuted,
              height: 1.45)),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: TextField(
                controller: search,
                onChanged: (_) => onChanged(),
                decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search by name')),
          ),
          const SizedBox(width: 10),
          Badge(
            isLabelVisible: activeFilterCount > 0,
            label: Text('$activeFilterCount'),
            child: IconButton.filledTonal(
              tooltip: 'Filter professionals',
              onPressed: onOpenFilters,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
    ]);
  }
}

class _Drop extends StatelessWidget {
  const _Drop(
      {required this.value,
      required this.hint,
      required this.items,
      required this.onChanged});
  final String? value;
  final String hint;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: hint),
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('Any')),
        ...items.map((item) => DropdownMenuItem(value: item, child: Text(item)))
      ],
      onChanged: onChanged,
    );
  }
}

class _LoadingProfessionals extends StatelessWidget {
  const _LoadingProfessionals();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.42, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: Column(
        children: List.generate(
          3,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index == 2 ? 0 : 14),
            child: const _ProfessionalSkeletonCard(),
          ),
        ),
      ),
    );
  }
}

class _ProfessionalSkeletonCard extends StatelessWidget {
  const _ProfessionalSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark
        ? AppColors.darkElevated.withValues(alpha: 0.8)
        : Colors.white.withValues(alpha: 0.74);
    final line = dark
        ? AppColors.darkDivider.withValues(alpha: 0.8)
        : AppColors.mintGreenExact.withValues(alpha: 0.9);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
            color: dark
                ? AppColors.darkDivider
                : Colors.white.withValues(alpha: 0.86)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _SkeletonBlock(width: 64, height: 64, radius: 999, color: line),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBlock(width: double.infinity, height: 16),
                    SizedBox(height: 10),
                    _SkeletonBlock(width: 150, height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _SkeletonBlock(width: double.infinity, height: 12),
          const SizedBox(height: 10),
          const _SkeletonBlock(width: double.infinity, height: 12),
          const SizedBox(height: 18),
          const _SkeletonBlock(width: double.infinity, height: 48, radius: 18),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 12,
    this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ??
            (dark
                ? AppColors.darkDivider.withValues(alpha: 0.76)
                : AppColors.mintGreenExact.withValues(alpha: 0.82)),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _NoProfessionalsState extends StatelessWidget {
  const _NoProfessionalsState({
    required this.onAiSupport,
    required this.onReflections,
    required this.showDebugMocks,
    required this.debugMocksEnabled,
    required this.onToggleDebugMocks,
  });

  final VoidCallback onAiSupport;
  final VoidCallback onReflections;
  final bool showDebugMocks;
  final bool debugMocksEnabled;
  final VoidCallback onToggleDebugMocks;

  static const _cards = [
    (
      Icons.spa_rounded,
      'How therapy works',
      'A session is a private conversation where you can name what feels heavy and find next steps.'
    ),
    (
      Icons.event_available_rounded,
      'What to expect during your first session',
      'Your first meeting is usually gentle: goals, concerns, preferences, and what support should feel like.'
    ),
    (
      Icons.psychology_alt_rounded,
      'Understanding anxiety support',
      'Anxiety care can include grounding skills, thought patterns, sleep support, and gradual confidence building.'
    ),
    (
      Icons.self_improvement_rounded,
      'Finding calm in difficult moments',
      'Small anchors like breathing, journaling, movement, or a trusted voice can help you get through the next moment.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: Column(
        key: const ValueKey('no-professionals'),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
            decoration: BoxDecoration(
              color: dark
                  ? AppColors.darkSurface.withValues(alpha: 0.94)
                  : Colors.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: dark
                    ? AppColors.darkDivider
                    : Colors.white.withValues(alpha: 0.88),
              ),
              boxShadow: [
                BoxShadow(
                  color: (dark ? Colors.black : AppColors.deepGreen)
                      .withValues(alpha: dark ? 0.18 : 0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              children: [
                const _CareIllustration(),
                const SizedBox(height: 22),
                Text(
                  'No professionals available just yet',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900, height: 1.12),
                ),
                const SizedBox(height: 12),
                Text(
                  'We’re carefully onboarding verified mental health professionals to create a safe and supportive space.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'You can still explore reflections, track moods, and use AI support while we grow the community.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                    height: 1.4,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 22),
                AppPrimaryButton(
                  label: 'Talk to AI Support',
                  icon: Icons.chat_bubble_rounded,
                  onPressed: onAiSupport,
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Explore Reflections',
                  icon: Icons.menu_book_rounded,
                  isOutlined: true,
                  onPressed: onReflections,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.schedule_rounded),
                  label: const Text('Check back later'),
                ),
                if (showDebugMocks) ...[
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Preview sample professional cards'),
                    subtitle:
                        const Text('Debug only. Hidden in release builds.'),
                    value: debugMocksEnabled,
                    onChanged: (_) => onToggleDebugMocks(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          ..._cards.map(
            (card) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SupportInfoCard(
                icon: card.$1,
                title: card.$2,
                body: card.$3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CareIllustration extends StatelessWidget {
  const _CareIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      height: 126,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 132,
            height: 108,
            decoration: BoxDecoration(
              color: AppColors.mintGreenExact.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(46),
            ),
          ),
          Positioned(
            top: 8,
            right: 18,
            child: Icon(Icons.eco_rounded,
                color: AppColors.primaryGreen.withValues(alpha: 0.55),
                size: 42),
          ),
          Positioned(
            left: 26,
            bottom: 24,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.favorite_rounded,
                  color: AppColors.primaryGreen),
            ),
          ),
          Positioned(
            right: 30,
            bottom: 22,
            child: Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                  color: AppColors.primaryGreen, shape: BoxShape.circle),
              child: const Icon(Icons.support_agent_rounded,
                  color: AppColors.lightCream, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportInfoCard extends StatelessWidget {
  const _SupportInfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkSurface.withValues(alpha: 0.86)
            : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: dark
              ? AppColors.darkDivider
              : Colors.white.withValues(alpha: 0.8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: dark ? AppColors.darkElevated : AppColors.mintGreenExact,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon,
                color:
                    dark ? AppColors.darkPrimaryGreen : AppColors.primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    color: dark ? AppColors.darkMutedText : AppColors.textMuted,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoFilteredProfessionalsState extends StatelessWidget {
  const _NoFilteredProfessionalsState({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return _CareMessageCard(
      icon: Icons.search_off_rounded,
      title: 'No matches for those filters',
      body:
          'Try widening the filters while we continue onboarding more verified professionals.',
      action: AppButton(
        label: 'Clear Filters',
        icon: Icons.close_rounded,
        isOutlined: true,
        onPressed: onClear,
      ),
    );
  }
}

class _CareErrorState extends StatelessWidget {
  const _CareErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _CareMessageCard(
      icon: Icons.wifi_off_rounded,
      title: 'We couldn’t load care options',
      body: message,
      action: AppPrimaryButton(
        label: 'Try Again',
        icon: Icons.refresh_rounded,
        onPressed: onRetry,
      ),
    );
  }
}

class _CareMessageCard extends StatelessWidget {
  const _CareMessageCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkSurface.withValues(alpha: 0.92)
            : Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Icon(icon,
              color: dark ? AppColors.darkPrimaryGreen : AppColors.primaryGreen,
              size: 42),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark ? AppColors.darkMutedText : AppColors.textMuted,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          action,
        ],
      ),
    );
  }
}
