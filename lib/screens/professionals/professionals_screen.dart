import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../models/professional.dart';
import '../../services/supabase_service.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/professional_card.dart';
import 'mock_professionals.dart';

class ProfessionalsScreen extends StatefulWidget {
  const ProfessionalsScreen({super.key});

  @override
  State<ProfessionalsScreen> createState() => _ProfessionalsScreenState();
}

class _ProfessionalsScreenState extends State<ProfessionalsScreen> {
  final _search = TextEditingController();
  String? _service;
  String? _gender;
  String? _price;
  String? _language;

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
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final supabase = const SupabaseService();
    return GradientScaffold(
      appBar: AppBar(title: const Text('Care')),
      child: FutureBuilder<List<Professional>>(
        future: supabase.isConfigured
            ? supabase.listVerifiedProfessionals()
            : Future.value(mockProfessionals),
        builder: (context, snapshot) {
          final professionals = _filter(snapshot.data ?? mockProfessionals);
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
              final professional = professionals[index - 1];
              return ProfessionalCard(
                professional: professional,
                onViewProfile: () =>
                    context.go('/professionals/${professional.id}'),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemCount: professionals.length + 1,
          );
        },
      ),
    );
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
              setState(() {});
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
