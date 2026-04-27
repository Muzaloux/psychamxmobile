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
  final bool verified;
}
