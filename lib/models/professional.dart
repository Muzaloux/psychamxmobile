class Professional {
  const Professional({
    required this.id,
    required this.name,
    required this.specialty,
    required this.language,
    required this.priceFcfa,
    required this.bio,
    required this.experience,
    required this.availableSlots,
    this.location,
    this.phone,
    this.profileImageUrl,
    this.gender = 'Prefer not to say',
    this.specialties = const [],
    this.sessionTypes = const [
      'Chat Session',
      'Voice Session',
      'Video Session'
    ],
    this.verified = true,
  });

  final String id;
  final String name;
  final String specialty;
  final String language;
  final int priceFcfa;
  final String bio;
  final String experience;
  final List<String> availableSlots;
  final String? location;
  final String? phone;
  final String? profileImageUrl;
  final String gender;
  final List<String> specialties;
  final List<String> sessionTypes;
  final bool verified;

  factory Professional.fromMap(Map<String, dynamic> map) {
    final languages = (map['languages'] as List<dynamic>?)
            ?.map((item) => item.toString())
            .toList() ??
        const <String>[];
    final availability = map['availability'];
    final slots = _slotsFromAvailability(availability);
    final specialties = (map['specialties'] as List<dynamic>?)
            ?.map((item) => item.toString())
            .toList() ??
        const <String>[];
    final sessionTypes = (map['session_types'] as List<dynamic>?)
            ?.map((item) => item.toString())
            .toList() ??
        const <String>[];
    final experienceYears = (map['experience_years'] as num?)?.toInt() ?? 0;

    return Professional(
      id: map['id'] as String,
      name: (map['full_name'] as String?) ?? 'Professional',
      specialty: (map['profession'] as String?) ??
          (map['specialty'] as String?) ??
          'Mental health professional',
      language: languages.isEmpty ? 'Not specified' : languages.join('/'),
      priceFcfa: (map['price_xaf'] as num?)?.toInt() ?? 0,
      bio: (map['bio'] as String?) ?? 'Supportive care profile coming soon.',
      experience: experienceYears <= 0
          ? 'Experience not listed'
          : '$experienceYears years',
      availableSlots: slots,
      location: map['location'] as String?,
      phone: map['phone'] as String?,
      profileImageUrl: (map['profile_photo_url'] as String?) ??
          map['profile_image_url'] as String?,
      gender: (map['gender'] as String?) ?? 'Prefer not to say',
      specialties: specialties,
      sessionTypes: sessionTypes.isEmpty
          ? const ['Chat Session', 'Voice Session', 'Video Session']
          : sessionTypes,
      verified: (map['verified'] as bool?) ?? false,
    );
  }

  static List<String> _slotsFromAvailability(dynamic availability) {
    if (availability is Map && availability['slots'] is List) {
      return (availability['slots'] as List)
          .map((item) => item.toString())
          .toList();
    }
    if (availability is List) {
      return availability.map((item) => item.toString()).toList();
    }
    return const ['Today, 4:00 PM', 'Tomorrow, 10:00 AM', 'Friday, 2:30 PM'];
  }
}
