/// Verified Nigerian crisis contacts used by the static, offline-capable
/// safety surfaces. Re-verify quarterly before any public release.
class CrisisResource {
  const CrisisResource({
    required this.name,
    required this.phone,
    required this.description,
    this.hours,
    this.whatsapp,
    this.isEmergency = false,
  });

  final String name;
  final String phone;
  final String description;
  final String? hours;
  final String? whatsapp;
  final bool isEmergency;
}

const crisisLastVerified = 'November 2026';

const crisisResources = <CrisisResource>[
  CrisisResource(
    name: 'National emergency',
    phone: '112',
    description: 'Police, fire and ambulance. Use this if someone is in immediate danger.',
    hours: '24/7 · toll-free',
    isEmergency: true,
  ),
  CrisisResource(
    name: 'Lagos State emergency',
    phone: '767',
    description: 'Emergency response within Lagos State.',
    hours: '24/7 · toll-free',
    isEmergency: true,
  ),
  CrisisResource(
    name: 'Safe Place Nigeria',
    phone: '0800 800 2000',
    description:
        'Free, confidential mental health support from trained counsellors.',
    hours: '24/7 · toll-free',
  ),
  CrisisResource(
    name: 'Lagos Lifeline',
    phone: '0700 000 6463',
    description: 'Crisis support and counselling from the Lagos State Ministry of Health. Open to anyone in Nigeria.',
    hours: '24/7 · toll-free',
    whatsapp: '0909 000 6463',
  ),
  CrisisResource(
    name: 'SURPIN',
    phone: '0800 078 7746',
    description: 'Suicide Research and Prevention Initiative. Trained counsellors for suicide prevention and crisis support.',
    hours: '24/7 · toll-free',
  ),
  CrisisResource(
    name: 'MANI',
    phone: '0809 111 6264',
    description: 'Mentally Aware Nigeria Initiative. Emotional support and referral by volunteer counsellors.',
    hours: 'Weekdays, 9am–5pm',
    whatsapp: '0916 841 7413',
  ),
];

/// Under-18 callers are routed to child-specific support rather than the
/// adult product. This is intentionally separate from the adult directory.
const underageResources = <CrisisResource>[
  CrisisResource(
    name: 'Cece Yara child helpline',
    phone: '0800 800 8001',
    description: 'Free, confidential support for children and young people.',
    hours: '24/7 · toll-free',
  ),
  CrisisResource(
    name: 'National emergency',
    phone: '112',
    description:
        'If you are in immediate danger, call the national emergency line.',
    hours: '24/7 · toll-free',
    isEmergency: true,
  ),
];

const nearestHospitalHint =
    'If you can get to a hospital safely, go to the nearest emergency department. '
    'You do not have to explain everything perfectly.';
