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

    // Insert into database
    await _cardsDao.insertCard(CardsCompanion.insert(
      id: id,
      encryptedContent: encryptedContent,
      encryptedDek: encryptedDek,
      cardType: Value(_cardTypeToString(input.cardType)),
      filingStatus: const Value('unfiled'),
      createdAt: now,
      updatedAt: now,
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

    // If content is being updated, re-encrypt
    if (input.content != null) {
      // Decrypt existing DEK
      final dek = await _cryptoService.decryptDek(
        encryptedDek: existingCard.encryptedDek,
        vaultRootKey: _vaultRootKey,
      );

      // Encrypt new content
      final contentBytes = Uint8List.fromList(utf8.encode(input.content!));
      final encryptedContent = await _cryptoService.encryptContent(
        plaintext: contentBytes,
        dek: dek,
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

    return CardModel(
      id: card.id,
      content: content,
      cardType: _parseCardType(card.cardType),
      filingStatus: _parseFilingStatus(card.filingStatus),
      createdAt: card.createdAt,
      updatedAt: card.updatedAt,
      isDeleted: card.isDeleted,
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
}
