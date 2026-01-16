import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../database/database.dart';
import '../../../../database/daos/cards_dao.dart';
import '../../../../encryption/data/services/crypto_service.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';

/// Implementation of [CardRepository] with encryption.
class CardRepositoryImpl implements CardRepository {
  final CardsDao _cardsDao;
  final CryptoService _cryptoService;
  final Uint8List _vaultRootKey;

  CardRepositoryImpl({
    required CardsDao cardsDao,
    required CryptoService cryptoService,
    required Uint8List vaultRootKey,
  })  : _cardsDao = cardsDao,
        _cryptoService = cryptoService,
        _vaultRootKey = vaultRootKey;

  // ============================================================
  // CARD OPERATIONS
  // ============================================================

  @override
  Future<List<CardModel>> getAllCards() async {
    final cards = await _cardsDao.getAllCards();
    return Future.wait(cards.map(_decryptCard));
  }

  @override
  Future<CardModel?> getCardById(String id) async {
    final card = await _cardsDao.getCardById(id);
    if (card == null) return null;
    return _decryptCard(card);
  }

  @override
  Future<List<CardModel>> getUnfiledCards() async {
    final cards = await _cardsDao.getUnfiledCards();
    return Future.wait(cards.map(_decryptCard));
  }

  @override
  Stream<List<CardModel>> watchAllCards() {
    return _cardsDao.watchAllCards().asyncMap((cards) async {
      return Future.wait(cards.map(_decryptCard));
    });
  }

  @override
  Stream<List<CardModel>> watchUnfiledCards() {
    return _cardsDao.watchUnfiledCards().asyncMap((cards) async {
      return Future.wait(cards.map(_decryptCard));
    });
  }

  @override
  Future<CardModel> createCard(CreateCardInput input) async {
    final id = const Uuid().v4();
    final now = DateTime.now();

    // Generate DEK for this card
    final dek = _cryptoService.generateDek();

    // Encrypt content with DEK
    final contentBytes = Uint8List.fromList(utf8.encode(input.content));
    final encryptedContent = await _cryptoService.encryptContent(
      plaintext: contentBytes,
      dek: dek,
    );

    // Encrypt DEK with VRK
    final encryptedDek = await _cryptoService.encryptDek(
      dek: dek,
      vaultRootKey: _vaultRootKey,
    );

    // Encrypt optional life log fields
    Uint8List? encryptedLogTitle;
    if (input.logTitle != null) {
      final titleBytes = Uint8List.fromList(utf8.encode(input.logTitle!));
      encryptedLogTitle = await _cryptoService.encryptContent(
        plaintext: titleBytes,
        dek: dek,
      );
    }

    Uint8List? encryptedLocation;
    if (input.location != null) {
      final locationBytes = Uint8List.fromList(utf8.encode(input.location!));
      encryptedLocation = await _cryptoService.encryptContent(
        plaintext: locationBytes,
        dek: dek,
      );
    }

    // Insert into database
    await _cardsDao.insertCard(CardsCompanion.insert(
      id: id,
      encryptedContent: encryptedContent,
      encryptedDek: encryptedDek,
      cardType: Value(_cardTypeToString(input.cardType)),
      filingStatus: const Value('unfiled'),
      createdAt: now,
      updatedAt: now,
      // Life log fields
      loggedAt: Value(input.loggedAt),
      encryptedLogTitle: Value(encryptedLogTitle),
      encryptedLocation: Value(encryptedLocation),
      mood: Value(input.mood != null ? _moodToString(input.mood!) : null),
      tags: Value(input.tags.isNotEmpty ? jsonEncode(input.tags) : null),
      logCategory: Value(input.logCategory != null
          ? _logCategoryToString(input.logCategory!)
          : null),
    ));

    // Create canvas position if provided
    if (input.position != null) {
      await _cardsDao.upsertCanvasPosition(CanvasPositionsCompanion.insert(
        cardId: id,
        positionX: Value(input.position!.x),
        positionY: Value(input.position!.y),
        width: Value(input.position!.width),
        height: Value(input.position!.height),
        zIndex: Value(input.position!.zIndex),
        updatedAt: now,
      ));
    } else {
      // Calculate smart position based on existing cards
      final smartPosition = await _calculateSmartPosition();
      await _cardsDao.upsertCanvasPosition(CanvasPositionsCompanion.insert(
        cardId: id,
        positionX: Value(smartPosition.x),
        positionY: Value(smartPosition.y),
        zIndex: Value(smartPosition.zIndex),
        updatedAt: now,
      ));
    }

    return CardModel(
      id: id,
      content: input.content,
      cardType: input.cardType,
      filingStatus: FilingStatus.unfiled,
      createdAt: now,
      updatedAt: now,
      // Life log fields
      loggedAt: input.loggedAt,
      logTitle: input.logTitle,
      location: input.location,
      mood: input.mood,
      tags: input.tags,
      logCategory: input.logCategory,
    );
  }

  @override
  Future<CardModel?> updateCard(String id, UpdateCardInput input) async {
    final existingCard = await _cardsDao.getCardById(id);
    if (existingCard == null) return null;

    final now = DateTime.now();
    var companion = CardsCompanion(
      updatedAt: Value(now),
    );

    // Decrypt existing DEK (needed for any encrypted field updates)
    Uint8List? dek;
    Future<Uint8List> getDek() async {
      dek ??= await _cryptoService.decryptDek(
        encryptedDek: existingCard.encryptedDek,
        vaultRootKey: _vaultRootKey,
      );
      return dek!;
    }

    // If content is being updated, re-encrypt
    if (input.content != null) {
      final contentBytes = Uint8List.fromList(utf8.encode(input.content!));
      final encryptedContent = await _cryptoService.encryptContent(
        plaintext: contentBytes,
        dek: await getDek(),
      );

      companion = companion.copyWith(
        encryptedContent: Value(encryptedContent),
      );
    }

    if (input.cardType != null) {
      companion = companion.copyWith(
        cardType: Value(_cardTypeToString(input.cardType!)),
      );
    }

    if (input.filingStatus != null) {
      companion = companion.copyWith(
        filingStatus: Value(_filingStatusToString(input.filingStatus!)),
      );
    }

    // Life log fields
    if (input.loggedAt != null) {
      companion = companion.copyWith(loggedAt: Value(input.loggedAt));
    } else if (input.clearLoggedAt == true) {
      companion = companion.copyWith(loggedAt: const Value(null));
    }

    if (input.logTitle != null) {
      final titleBytes = Uint8List.fromList(utf8.encode(input.logTitle!));
      final encryptedLogTitle = await _cryptoService.encryptContent(
        plaintext: titleBytes,
        dek: await getDek(),
      );
      companion = companion.copyWith(encryptedLogTitle: Value(encryptedLogTitle));
    } else if (input.clearLogTitle == true) {
      companion = companion.copyWith(encryptedLogTitle: const Value(null));
    }

    if (input.location != null) {
      final locationBytes = Uint8List.fromList(utf8.encode(input.location!));
      final encryptedLocation = await _cryptoService.encryptContent(
        plaintext: locationBytes,
        dek: await getDek(),
      );
      companion = companion.copyWith(encryptedLocation: Value(encryptedLocation));
    } else if (input.clearLocation == true) {
      companion = companion.copyWith(encryptedLocation: const Value(null));
    }

    if (input.mood != null) {
      companion = companion.copyWith(mood: Value(_moodToString(input.mood!)));
    } else if (input.clearMood == true) {
      companion = companion.copyWith(mood: const Value(null));
    }

    if (input.tags != null) {
      companion = companion.copyWith(
        tags: Value(input.tags!.isNotEmpty ? jsonEncode(input.tags!) : null),
      );
    }

    if (input.logCategory != null) {
      companion = companion.copyWith(
        logCategory: Value(_logCategoryToString(input.logCategory!)),
      );
    } else if (input.clearLogCategory == true) {
      companion = companion.copyWith(logCategory: const Value(null));
    }

    await _cardsDao.updateCard(id, companion);

    // Return updated card
    return getCardById(id);
  }

  @override
  Future<bool> deleteCard(String id) async {
    final result = await _cardsDao.deleteCard(id);
    if (result) {
      await _cardsDao.deleteCanvasPosition(id);
    }
    return result;
  }

  @override
  Future<bool> updateFilingStatus(String id, FilingStatus status) {
    return _cardsDao.updateFilingStatus(id, _filingStatusToString(status));
  }

  // ============================================================
  // CANVAS OPERATIONS
  // ============================================================

  @override
  Future<List<CardWithPositionModel>> getCardsWithPositions() async {
    final cardsWithPos = await _cardsDao.getCardsWithPositions();
    return Future.wait(cardsWithPos.map(_decryptCardWithPosition));
  }

  @override
  Stream<List<CardWithPositionModel>> watchCardsWithPositions() {
    return _cardsDao.watchCardsWithPositions().asyncMap((cards) async {
      return Future.wait(cards.map(_decryptCardWithPosition));
    });
  }

  @override
  Future<void> updateCardPosition(String cardId, CanvasPositionModel position) {
    return _cardsDao.upsertCanvasPosition(CanvasPositionsCompanion(
      cardId: Value(cardId),
      positionX: Value(position.x),
      positionY: Value(position.y),
      width: Value(position.width),
      height: Value(position.height),
      zIndex: Value(position.zIndex),
      updatedAt: Value(DateTime.now()),
    ));
  }

  // ============================================================
  // PRIVATE HELPERS
  // ============================================================

  /// Calculate a smart position for a new card based on existing cards.
  /// Uses a cascading grid pattern to avoid overlap.
  Future<({double x, double y, int zIndex})> _calculateSmartPosition() async {
    final existingPositions = await _cardsDao.getAllCanvasPositions();

    if (existingPositions.isEmpty) {
      // First card - place at initial position
      return (x: 50.0, y: 50.0, zIndex: 0);
    }

    // Configuration for card layout
    const double cardWidth = 200.0;
    const double cardHeight = 150.0;
    const double horizontalGap = 30.0;
    const double verticalGap = 30.0;
    const double startX = 50.0;
    const double startY = 50.0;
    const double maxY = 800.0; // Reset to new column after this Y

    // Find the highest z-index
    int maxZIndex = 0;
    for (final pos in existingPositions) {
      if (pos.zIndex > maxZIndex) {
        maxZIndex = pos.zIndex;
      }
    }

    // Create a set of occupied grid cells for quick lookup
    final occupiedCells = <String>{};
    for (final pos in existingPositions) {
      // Calculate which grid cell this card occupies
      final cellX = ((pos.positionX - startX) / (cardWidth + horizontalGap)).floor();
      final cellY = ((pos.positionY - startY) / (cardHeight + verticalGap)).floor();
      occupiedCells.add('$cellX,$cellY');
    }

    // Find the first empty cell using a cascading pattern
    int col = 0;
    int row = 0;
    while (occupiedCells.contains('$col,$row')) {
      row++;
      if (startY + row * (cardHeight + verticalGap) > maxY) {
        // Start new column
        row = 0;
        col++;
      }
    }

    final x = startX + col * (cardWidth + horizontalGap);
    final y = startY + row * (cardHeight + verticalGap);

    return (x: x, y: y, zIndex: maxZIndex + 1);
  }

  Future<CardModel> _decryptCard(Card card) async {
    // Decrypt DEK
    final dek = await _cryptoService.decryptDek(
      encryptedDek: card.encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    // Decrypt content
    final contentBytes = await _cryptoService.decryptContent(
      ciphertext: card.encryptedContent,
      dek: dek,
    );

    final content = utf8.decode(contentBytes);

    // Decrypt optional life log fields
    String? logTitle;
    if (card.encryptedLogTitle != null) {
      final titleBytes = await _cryptoService.decryptContent(
        ciphertext: card.encryptedLogTitle!,
        dek: dek,
      );
      logTitle = utf8.decode(titleBytes);
    }

    String? location;
    if (card.encryptedLocation != null) {
      final locationBytes = await _cryptoService.decryptContent(
        ciphertext: card.encryptedLocation!,
        dek: dek,
      );
      location = utf8.decode(locationBytes);
    }

    // Parse tags from JSON
    List<String> tags = [];
    if (card.tags != null && card.tags!.isNotEmpty) {
      try {
        tags = List<String>.from(jsonDecode(card.tags!) as List);
      } catch (_) {
        // Ignore parse errors
      }
    }

    return CardModel(
      id: card.id,
      content: content,
      cardType: _parseCardType(card.cardType),
      filingStatus: _parseFilingStatus(card.filingStatus),
      createdAt: card.createdAt,
      updatedAt: card.updatedAt,
      isDeleted: card.isDeleted,
      // Life log fields
      loggedAt: card.loggedAt,
      logTitle: logTitle,
      location: location,
      mood: card.mood != null ? _parseMood(card.mood!) : null,
      tags: tags,
      logCategory:
          card.logCategory != null ? _parseLogCategory(card.logCategory!) : null,
    );
  }

  Future<CardWithPositionModel> _decryptCardWithPosition(
    CardWithPosition dbCardWithPos,
  ) async {
    final cardModel = await _decryptCard(dbCardWithPos.card);

    final pos = dbCardWithPos.position;
    final canvasPosition = pos != null
        ? CanvasPositionModel(
            x: pos.positionX,
            y: pos.positionY,
            width: pos.width,
            height: pos.height,
            zIndex: pos.zIndex,
          )
        : CanvasPositionModel.defaultPosition;

    return CardWithPositionModel(
      card: cardModel,
      position: canvasPosition,
    );
  }

  CardType _parseCardType(String value) {
    switch (value) {
      case 'voice_memo':
        return CardType.voiceMemo;
      case 'photo':
        return CardType.photo;
      case 'checklist':
        return CardType.checklist;
      case 'sketch':
        return CardType.sketch;
      default:
        return CardType.text;
    }
  }

  String _cardTypeToString(CardType type) {
    switch (type) {
      case CardType.voiceMemo:
        return 'voice_memo';
      case CardType.photo:
        return 'photo';
      case CardType.checklist:
        return 'checklist';
      case CardType.sketch:
        return 'sketch';
      case CardType.text:
        return 'text';
    }
  }

  FilingStatus _parseFilingStatus(String value) {
    switch (value) {
      case 'filed':
        return FilingStatus.filed;
      case 'dismissed':
        return FilingStatus.dismissed;
      default:
        return FilingStatus.unfiled;
    }
  }

  String _filingStatusToString(FilingStatus status) {
    switch (status) {
      case FilingStatus.filed:
        return 'filed';
      case FilingStatus.dismissed:
        return 'dismissed';
      case FilingStatus.unfiled:
        return 'unfiled';
    }
  }

  Mood _parseMood(String value) {
    switch (value) {
      case 'happy':
        return Mood.happy;
      case 'excited':
        return Mood.excited;
      case 'grateful':
        return Mood.grateful;
      case 'calm':
        return Mood.calm;
      case 'tired':
        return Mood.tired;
      case 'anxious':
        return Mood.anxious;
      case 'sad':
        return Mood.sad;
      case 'angry':
        return Mood.angry;
      default:
        return Mood.neutral;
    }
  }

  String _moodToString(Mood mood) {
    switch (mood) {
      case Mood.happy:
        return 'happy';
      case Mood.excited:
        return 'excited';
      case Mood.grateful:
        return 'grateful';
      case Mood.calm:
        return 'calm';
      case Mood.neutral:
        return 'neutral';
      case Mood.tired:
        return 'tired';
      case Mood.anxious:
        return 'anxious';
      case Mood.sad:
        return 'sad';
      case Mood.angry:
        return 'angry';
    }
  }

  LifeLogCategory _parseLogCategory(String value) {
    switch (value) {
      case 'diary':
        return LifeLogCategory.diary;
      case 'event':
        return LifeLogCategory.event;
      case 'milestone':
        return LifeLogCategory.milestone;
      case 'memory':
        return LifeLogCategory.memory;
      default:
        return LifeLogCategory.diary;
    }
  }

  String _logCategoryToString(LifeLogCategory category) {
    switch (category) {
      case LifeLogCategory.diary:
        return 'diary';
      case LifeLogCategory.event:
        return 'event';
      case LifeLogCategory.milestone:
        return 'milestone';
      case LifeLogCategory.memory:
        return 'memory';
    }
  }

  // ============================================================
  // LIFE LOG OPERATIONS
  // ============================================================

  @override
  Stream<List<CardModel>> watchLoggedCards() {
    return _cardsDao.watchLoggedCards().asyncMap((cards) async {
      return Future.wait(cards.map(_decryptCard));
    });
  }

  @override
  Future<List<CardModel>> getLoggedCards() async {
    final cards = await _cardsDao.getLoggedCards();
    return Future.wait(cards.map(_decryptCard));
  }

  @override
  Stream<List<CardModel>> watchLoggedCardsForMonth(int year, int month) {
    return _cardsDao.watchLoggedCardsForMonth(year, month).asyncMap((cards) async {
      return Future.wait(cards.map(_decryptCard));
    });
  }

  @override
  Future<List<CardModel>> getLoggedCardsForDate(DateTime date) async {
    final cards = await _cardsDao.getLoggedCardsForDate(date);
    return Future.wait(cards.map(_decryptCard));
  }

  @override
  Future<List<DateTime>> getMonthsWithLoggedCards() {
    return _cardsDao.getMonthsWithLoggedCards();
  }

  @override
  Future<Set<int>> getDaysWithLoggedCardsInMonth(int year, int month) {
    return _cardsDao.getDaysWithLoggedCardsInMonth(year, month);
  }
}
