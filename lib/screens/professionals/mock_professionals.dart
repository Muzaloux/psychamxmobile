import '../../models/professional.dart';

const mockProfessionals = [
  Professional(
    id: 'brenda-ndi',
    name: 'Dr. Brenda Ndi',
    specialty: 'Clinical Psychologist',
    language: 'English/French',
    priceFcfa: 7500,
    bio: 'Brenda supports adults and young people through anxiety, stress, grief, and relationship pressure with calm, practical care.',
    experience: '9 years of counselling and community wellbeing support.',
    availableSlots: ['Today, 4:00 PM', 'Tomorrow, 9:30 AM', 'Friday, 2:00 PM'],
  ),
  Professional(
    id: 'alain-mbah',
    name: 'Dr. Alain Mbah',
    specialty: 'Psychiatrist',
    language: 'French',
    priceFcfa: 10000,
    bio: 'Alain helps clients understand what they are going through, explore care options, and build steady long-term support.',
    experience: '12 years across psychiatry and private practice.',
    availableSlots: ['Today, 6:00 PM', 'Thursday, 11:00 AM', 'Saturday, 10:00 AM'],
  ),
  Professional(
    id: 'cynthia-neba',
    name: 'Ms. Cynthia Neba',
    specialty: 'Therapist',
    language: 'English',
    priceFcfa: 5000,
    bio: 'Cynthia focuses on emotional resilience, family stress, and everyday coping tools for students and working adults.',
    experience: '6 years of therapy and psychosocial support.',
    availableSlots: ['Tomorrow, 1:00 PM', 'Thursday, 5:00 PM', 'Sunday, 3:00 PM'],
  ),
  Professional(
    id: 'junior-tchoumba',
    name: 'Mr. Junior Tchoumba',
    specialty: 'Counsellor',
    language: 'English/French',
    priceFcfa: 5000,
    bio: 'Junior offers supportive counselling for stress, confidence, career pressure, and difficult transitions.',
    experience: '5 years supporting youth and workplace wellbeing programs.',
    availableSlots: ['Today, 7:00 PM', 'Friday, 8:30 AM', 'Saturday, 4:30 PM'],
  ),
];

Professional findProfessional(String id) {
  return mockProfessionals.firstWhere((professional) => professional.id == id);
}
