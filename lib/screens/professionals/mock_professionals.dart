import '../../models/professional.dart';

const mockProfessionals = [
  Professional(
    id: 'brenda-ndi',
    name: 'Dr. Brenda Ndi',
    specialty: 'Clinical Psychologist',
    language: 'English/French',
    priceFcfa: 7500,
    bio:
        'Brenda supports adults and young people through anxiety, stress, grief, and relationship pressure with calm, practical care.',
    experience: '9 years of counselling and community wellbeing support.',
    availableSlots: ['Today, 4:00 PM', 'Tomorrow, 9:30 AM', 'Friday, 2:00 PM'],
    gender: 'Female',
    phone: '+237670000101',
    profileImageUrl:
        'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=600&q=80',
    specialties: ['anxiety', 'grief', 'relationship stress'],
    sessionTypes: [
      'Chat Session',
      'Voice Session',
      'Video Session',
      'Physical Session'
    ],
  ),
  Professional(
    id: 'alain-mbah',
    name: 'Dr. Alain Mbah',
    specialty: 'Psychiatrist',
    language: 'French',
    priceFcfa: 10000,
    bio:
        'Alain helps clients understand what they are going through, explore care options, and build steady long-term support.',
    experience: '12 years across psychiatry and private practice.',
    availableSlots: [
      'Today, 6:00 PM',
      'Thursday, 11:00 AM',
      'Saturday, 10:00 AM'
    ],
    gender: 'Male',
    phone: '+237670000202',
    profileImageUrl:
        'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?auto=format&fit=crop&w=600&q=80',
    specialties: ['depression', 'trauma recovery', 'severe stress'],
    sessionTypes: ['Voice Session', 'Video Session'],
  ),
  Professional(
    id: 'cynthia-neba',
    name: 'Ms. Cynthia Neba',
    specialty: 'Therapist',
    language: 'English',
    priceFcfa: 5000,
    bio:
        'Cynthia focuses on emotional resilience, family stress, and everyday coping tools for students and working adults.',
    experience: '6 years of therapy and psychosocial support.',
    availableSlots: [
      'Tomorrow, 1:00 PM',
      'Thursday, 5:00 PM',
      'Sunday, 3:00 PM'
    ],
    gender: 'Female',
    phone: '+237670000303',
    profileImageUrl:
        'https://images.unsplash.com/photo-1594824476967-48c8b964273f?auto=format&fit=crop&w=600&q=80',
    specialties: ['family pressure', 'burnout', 'relationship stress'],
    sessionTypes: ['Chat Session', 'Video Session'],
  ),
  Professional(
    id: 'junior-tchoumba',
    name: 'Mr. Junior Tchoumba',
    specialty: 'Counsellor',
    language: 'English/French',
    priceFcfa: 5000,
    bio:
        'Junior offers supportive counselling for stress, confidence, career pressure, and difficult transitions.',
    experience: '5 years supporting youth and workplace wellbeing programs.',
    availableSlots: ['Today, 7:00 PM', 'Friday, 8:30 AM', 'Saturday, 4:30 PM'],
    gender: 'Male',
    phone: '+237670000404',
    profileImageUrl:
        'https://images.unsplash.com/photo-1607990281513-2c110a25bd8c?auto=format&fit=crop&w=600&q=80',
    specialties: ['burnout', 'career pressure', 'family pressure'],
    sessionTypes: ['Chat Session', 'Voice Session', 'Physical Session'],
  ),
];

Professional findProfessional(String id) {
  return mockProfessionals.firstWhere((professional) => professional.id == id);
}
