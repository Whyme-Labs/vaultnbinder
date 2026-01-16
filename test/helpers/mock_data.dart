// Mock data fixtures for golden tests and screenshots
import 'dart:typed_data';

import 'package:vaultnbinder/features/cards/domain/entities/card_entity.dart';
import 'package:vaultnbinder/features/binder/domain/entities/record_entity.dart';

/// Mock Vault Root Key for testing (32 bytes of zeros - never use in production!)
final mockVaultRootKey = Uint8List(32);

/// Mock vault ID
const mockVaultId = 'test-vault-id-12345';

/// Mock device ID
const mockDeviceId = 'test-device-id-12345';

// =============================================================================
// MOCK CARDS FOR CANVAS
// =============================================================================

final mockCards = [
  CardModel(
    id: 'card-1',
    content: 'Call dentist to schedule annual checkup',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 10, 9, 30),
    updatedAt: DateTime(2026, 1, 10, 9, 30),
  ),
  CardModel(
    id: 'card-2',
    content:
        '# Weekend Trip Ideas\n\n- Visit the new art museum\n- Hike at Ridge Trail\n- Try that new Italian place',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 12, 14, 15),
    updatedAt: DateTime(2026, 1, 12, 14, 15),
  ),
  CardModel(
    id: 'card-3',
    content: '- Milk\n- Eggs\n- Bread\n- Coffee beans\n- Avocados',
    cardType: CardType.checklist,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 14, 8, 0),
    updatedAt: DateTime(2026, 1, 14, 8, 0),
  ),
  CardModel(
    id: 'card-4',
    content: 'Meeting notes from product review - discussed Q1 roadmap',
    cardType: CardType.text,
    filingStatus: FilingStatus.filed,
    createdAt: DateTime(2026, 1, 15, 11, 0),
    updatedAt: DateTime(2026, 1, 15, 11, 0),
  ),
  CardModel(
    id: 'card-5',
    content: 'Recipe: Grandma\'s chocolate chip cookies - need to scan the card',
    cardType: CardType.photo,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 15, 16, 30),
    updatedAt: DateTime(2026, 1, 15, 16, 30),
  ),
  CardModel(
    id: 'card-6',
    content: 'Voice memo: Ideas for birthday party planning',
    cardType: CardType.voiceMemo,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 16, 10, 0),
    updatedAt: DateTime(2026, 1, 16, 10, 0),
  ),
];

/// Cards with canvas positions for display
final mockCardsWithPositions = [
  CardWithPositionModel(
    card: mockCards[0],
    position: const CanvasPositionModel(x: 50, y: 80, width: 220, zIndex: 0),
  ),
  CardWithPositionModel(
    card: mockCards[1],
    position: const CanvasPositionModel(x: 300, y: 60, width: 250, zIndex: 1),
  ),
  CardWithPositionModel(
    card: mockCards[2],
    position: const CanvasPositionModel(x: 580, y: 100, width: 180, zIndex: 2),
  ),
  CardWithPositionModel(
    card: mockCards[3],
    position: const CanvasPositionModel(x: 100, y: 280, width: 200, zIndex: 3),
  ),
  CardWithPositionModel(
    card: mockCards[4],
    position: const CanvasPositionModel(x: 350, y: 320, width: 220, zIndex: 4),
  ),
  CardWithPositionModel(
    card: mockCards[5],
    position: const CanvasPositionModel(x: 600, y: 350, width: 200, zIndex: 5),
  ),
];

// =============================================================================
// MOCK CARDS FOR LIFE LOG (LOGGED CARDS)
// =============================================================================

final mockLoggedCards = [
  CardModel(
    id: 'log-1',
    content: 'Finally finished the home office renovation! Feels great to have a dedicated workspace.',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 5, 20, 0),
    updatedAt: DateTime(2026, 1, 5, 20, 0),
    loggedAt: DateTime(2026, 1, 5),
    logTitle: 'Home Office Complete!',
    mood: Mood.excited,
    tags: ['home', 'achievement'],
    logCategory: LifeLogCategory.milestone,
  ),
  CardModel(
    id: 'log-2',
    content: 'Had an amazing coffee at that new cafe downtown. The latte art was incredible.',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 10, 10, 30),
    updatedAt: DateTime(2026, 1, 10, 10, 30),
    loggedAt: DateTime(2026, 1, 10),
    logTitle: 'Great Coffee Discovery',
    location: 'Artisan Coffee Co.',
    mood: Mood.happy,
    tags: ['coffee', 'discovery'],
    logCategory: LifeLogCategory.memory,
  ),
  CardModel(
    id: 'log-3',
    content:
        'Reflecting on the week - made good progress on the project, but need to focus more on health. Starting morning walks tomorrow.',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 12, 21, 0),
    updatedAt: DateTime(2026, 1, 12, 21, 0),
    loggedAt: DateTime(2026, 1, 12),
    logTitle: 'Weekly Reflection',
    mood: Mood.calm,
    tags: ['reflection', 'goals'],
    logCategory: LifeLogCategory.diary,
  ),
  CardModel(
    id: 'log-4',
    content: 'Sarah\'s birthday dinner at Bella Italia. Great food and even better company!',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 14, 22, 0),
    updatedAt: DateTime(2026, 1, 14, 22, 0),
    loggedAt: DateTime(2026, 1, 14),
    logTitle: 'Sarah\'s Birthday',
    location: 'Bella Italia Restaurant',
    mood: Mood.happy,
    tags: ['friends', 'celebration'],
    logCategory: LifeLogCategory.event,
  ),
  CardModel(
    id: 'log-5',
    content: 'Feeling a bit overwhelmed with all the deadlines coming up. Need to prioritize better.',
    cardType: CardType.text,
    filingStatus: FilingStatus.unfiled,
    createdAt: DateTime(2026, 1, 16, 18, 0),
    updatedAt: DateTime(2026, 1, 16, 18, 0),
    loggedAt: DateTime(2026, 1, 16),
    logTitle: 'Deadline Stress',
    mood: Mood.anxious,
    tags: ['work', 'stress'],
    logCategory: LifeLogCategory.diary,
  ),
];

// =============================================================================
// MOCK RECORDS FOR BINDER
// =============================================================================

final mockRecords = [
  RecordModel(
    id: 'rec-1',
    label: 'Vanguard Investment Account',
    recordType: RecordType.asset,
    data: const RecordData.asset(
      assetType: 'investment',
      institution: 'Vanguard',
      accountNumber: '****4521',
      estimatedValue: 125000.00,
      currency: 'USD',
      notes: 'Retirement savings - target date fund',
    ),
    createdAt: DateTime(2025, 6, 15),
    updatedAt: DateTime(2026, 1, 10),
  ),
  RecordModel(
    id: 'rec-2',
    label: 'Primary Checking Account',
    recordType: RecordType.asset,
    data: const RecordData.asset(
      assetType: 'bank_account',
      institution: 'Chase Bank',
      accountNumber: '****8832',
      estimatedValue: 15420.50,
      currency: 'USD',
    ),
    createdAt: DateTime(2025, 3, 10),
    updatedAt: DateTime(2026, 1, 15),
  ),
  RecordModel(
    id: 'rec-3',
    label: 'Blue Cross Health Insurance',
    recordType: RecordType.coverage,
    data: RecordData.coverage(
      coverageType: 'health',
      provider: 'Blue Cross Blue Shield',
      policyNumber: 'BCBS-2024-78521',
      premium: 450.00,
      premiumFrequency: 'monthly',
      effectiveDate: DateTime(2025, 1, 1),
      expirationDate: DateTime(2025, 12, 31),
      deductible: 1500.00,
      notes: 'Family plan - covers dental and vision',
    ),
    createdAt: DateTime(2025, 1, 5),
    updatedAt: DateTime(2025, 12, 20),
  ),
  RecordModel(
    id: 'rec-4',
    label: 'Auto Insurance - Honda Civic',
    recordType: RecordType.coverage,
    data: RecordData.coverage(
      coverageType: 'auto',
      provider: 'State Farm',
      policyNumber: 'SF-AUTO-445521',
      premium: 125.00,
      premiumFrequency: 'monthly',
      effectiveDate: DateTime(2025, 6, 1),
      expirationDate: DateTime(2026, 6, 1),
      agentName: 'Mike Johnson',
      agentPhone: '555-0123',
    ),
    createdAt: DateTime(2025, 6, 1),
    updatedAt: DateTime(2025, 6, 1),
  ),
  RecordModel(
    id: 'rec-5',
    label: 'Dr. Sarah Chen - Family Doctor',
    recordType: RecordType.contact,
    data: const RecordData.contact(
      contactType: 'professional',
      firstName: 'Sarah',
      lastName: 'Chen',
      company: 'Wellness Medical Group',
      role: 'Family Medicine Physician',
      phone: '555-0456',
      email: 'dr.chen@wellnessmed.com',
      address: '123 Health Center Drive, Suite 200',
      notes: 'Annual checkup in March',
    ),
    createdAt: DateTime(2024, 8, 20),
    updatedAt: DateTime(2025, 11, 15),
  ),
  RecordModel(
    id: 'rec-6',
    label: 'Mom - Emergency Contact',
    recordType: RecordType.contact,
    data: RecordData.contact(
      contactType: 'family',
      firstName: 'Margaret',
      lastName: 'Smith',
      phone: '555-0789',
      email: 'mom@email.com',
      relationship: 'Mother',
      birthday: DateTime(1958, 4, 12),
      notes: 'Primary emergency contact',
    ),
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2025, 4, 12),
  ),
  RecordModel(
    id: 'rec-7',
    label: 'Home WiFi Network',
    recordType: RecordType.credential,
    data: const RecordData.credential(
      credentialType: 'other',
      service: 'Home Network',
      username: 'HomeNetwork_5G',
      password: '••••••••••••',
      notes: 'Router in living room cabinet',
    ),
    createdAt: DateTime(2025, 2, 1),
    updatedAt: DateTime(2025, 2, 1),
  ),
  RecordModel(
    id: 'rec-8',
    label: 'Netflix Account',
    recordType: RecordType.credential,
    data: const RecordData.credential(
      credentialType: 'login',
      service: 'Netflix',
      username: 'john.doe@email.com',
      password: '••••••••••••',
      url: 'https://netflix.com',
      notes: 'Premium 4K plan',
    ),
    createdAt: DateTime(2024, 5, 10),
    updatedAt: DateTime(2025, 8, 1),
  ),
  RecordModel(
    id: 'rec-9',
    label: 'Seasonal Allergies',
    recordType: RecordType.medical,
    data: const RecordData.medical(
      medicalType: 'allergy',
      name: 'Seasonal Allergies (Pollen)',
      severity: 'moderate',
      description: 'Spring and fall allergies to tree and grass pollen',
      notes: 'Take Claritin daily during allergy season',
    ),
    createdAt: DateTime(2024, 4, 1),
    updatedAt: DateTime(2025, 9, 15),
  ),
  RecordModel(
    id: 'rec-10',
    label: 'Car Loan - Honda Civic',
    recordType: RecordType.liability,
    data: LiabilityData(
      liabilityType: 'loan',
      institution: 'Honda Financial Services',
      accountNumber: '****7789',
      originalAmount: 28000.00,
      currentBalance: 18500.00,
      interestRate: 4.9,
      monthlyPayment: 450.00,
      dueDate: DateTime(2028, 6, 15),
      currency: 'USD',
    ),
    createdAt: DateTime(2023, 6, 15),
    updatedAt: DateTime(2026, 1, 1),
  ),
  RecordModel(
    id: 'rec-11',
    label: 'Birth Certificate',
    recordType: RecordType.document,
    data: const RecordData.document(
      documentType: 'certificate',
      issuer: 'County Records Office',
      documentNumber: 'BC-1990-123456',
      location: 'Filing cabinet - Important Documents folder',
      description: 'Original birth certificate',
    ),
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2024, 1, 1),
  ),
];

/// Get record counts by type for Binder UI
Map<RecordType, int> get mockRecordCountsByType {
  final counts = <RecordType, int>{};
  for (final record in mockRecords) {
    counts[record.recordType] = (counts[record.recordType] ?? 0) + 1;
  }
  return counts;
}

/// Filter records by type
List<RecordModel> getRecordsByType(RecordType? type) {
  if (type == null) return mockRecords;
  return mockRecords.where((r) => r.recordType == type).toList();
}

// =============================================================================
// MOCK AI CHAT MESSAGES
// =============================================================================

class MockAIChatMessage {
  final String content;
  final bool isUser;
  final DateTime timestamp;

  const MockAIChatMessage({
    required this.content,
    required this.isUser,
    required this.timestamp,
  });
}

final mockAIChatMessages = [
  MockAIChatMessage(
    content: 'What insurance policies do I have?',
    isUser: true,
    timestamp: DateTime(2026, 1, 16, 14, 30),
  ),
  MockAIChatMessage(
    content: '''Based on your Binder records, you have two insurance policies:

1. **Blue Cross Health Insurance** (BCBS-2024-78521)
   - Type: Health insurance (family plan)
   - Premium: \$450/month
   - Deductible: \$1,500
   - Includes dental and vision coverage

2. **State Farm Auto Insurance** (SF-AUTO-445521)
   - Type: Auto insurance for your Honda Civic
   - Premium: \$125/month
   - Agent: Mike Johnson (555-0123)
   - Valid until June 2026

Would you like more details about either policy?''',
    isUser: false,
    timestamp: DateTime(2026, 1, 16, 14, 30, 15),
  ),
];
