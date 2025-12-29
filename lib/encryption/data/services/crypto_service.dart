import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Core cryptographic operations using the cryptography package.
///
/// Provides:
/// - Key derivation (Argon2id) for passcode -> Vault Root Key
/// - DEK generation and envelope encryption
/// - Content encryption (XChaCha20-Poly1305)
class CryptoService {
  // Algorithms
  final _argon2id = Argon2id(
    parallelism: 1,
    memory: 65536, // 64MB
    iterations: 3,
    hashLength: 32,
  );

  final _cipher = Xchacha20.poly1305Aead();
  final _hash = Blake2b();

  // ============================================================
  // KEY DERIVATION
  // ============================================================

  /// Generate random salt for key derivation.
  Uint8List generateSalt() {
    final bytes = List<int>.generate(16, (_) => SecureRandom.defaultRandom.nextInt(256));
    return Uint8List.fromList(bytes);
  }

  /// Derive Vault Root Key from passcode using Argon2id.
  ///
  /// This is the master key that encrypts all DEKs.
  Future<Uint8List> deriveKeyFromPasscode({
    required String passcode,
    required Uint8List salt,
  }) async {
    final secretKey = await _argon2id.deriveKey(
      secretKey: SecretKey(utf8.encode(passcode)),
      nonce: salt,
    );

    final keyBytes = await secretKey.extractBytes();
    return Uint8List.fromList(keyBytes);
  }

  /// Derive SQLCipher database key from Vault Root Key.
  ///
  /// Uses a domain-separated derivation to get a separate key for the database.
  Future<Uint8List> deriveDatabaseKey(Uint8List vaultRootKey) async {
    final domainSeparator = utf8.encode('VAULTNBINDER_SQLCIPHER_V1');
    final combined = Uint8List.fromList([...vaultRootKey, ...domainSeparator]);

    final hash = await _hash.hash(combined);
    return Uint8List.fromList(hash.bytes);
  }

  // ============================================================
  // DATA ENCRYPTION KEY (DEK) OPERATIONS
  // ============================================================

  /// Generate a new random DEK for an object.
  Uint8List generateDek() {
    final bytes = List<int>.generate(32, (_) => SecureRandom.defaultRandom.nextInt(256));
    return Uint8List.fromList(bytes);
  }

  /// Encrypt DEK with Vault Root Key (envelope encryption).
  ///
  /// Returns nonce || ciphertext || mac.
  Future<Uint8List> encryptDek({
    required Uint8List dek,
    required Uint8List vaultRootKey,
  }) async {
    final secretKey = SecretKey(vaultRootKey);
    final secretBox = await _cipher.encrypt(
      dek,
      secretKey: secretKey,
    );

    // Combine nonce + ciphertext + mac
    final result = Uint8List.fromList([
      ...secretBox.nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);

    return result;
  }

  /// Decrypt DEK using Vault Root Key.
  Future<Uint8List> decryptDek({
    required Uint8List encryptedDek,
    required Uint8List vaultRootKey,
  }) async {
    // XChaCha20-Poly1305: 24 byte nonce, 16 byte mac
    const nonceLength = 24;
    const macLength = 16;

    final nonce = encryptedDek.sublist(0, nonceLength);
    final cipherText =
        encryptedDek.sublist(nonceLength, encryptedDek.length - macLength);
    final macBytes = encryptedDek.sublist(encryptedDek.length - macLength);

    final secretBox = SecretBox(
      cipherText,
      nonce: nonce,
      mac: Mac(macBytes),
    );

    final secretKey = SecretKey(vaultRootKey);
    final decrypted = await _cipher.decrypt(
      secretBox,
      secretKey: secretKey,
    );

    return Uint8List.fromList(decrypted);
  }

  // ============================================================
  // CONTENT ENCRYPTION
  // ============================================================

  /// Encrypt content with DEK using XChaCha20-Poly1305.
  ///
  /// Returns nonce || ciphertext || mac.
  Future<Uint8List> encryptContent({
    required Uint8List plaintext,
    required Uint8List dek,
  }) async {
    final secretKey = SecretKey(dek);
    final secretBox = await _cipher.encrypt(
      plaintext,
      secretKey: secretKey,
    );

    // Combine nonce + ciphertext + mac
    final result = Uint8List.fromList([
      ...secretBox.nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);

    return result;
  }

  /// Decrypt content with DEK.
  Future<Uint8List> decryptContent({
    required Uint8List ciphertext,
    required Uint8List dek,
  }) async {
    // XChaCha20-Poly1305: 24 byte nonce, 16 byte mac
    const nonceLength = 24;
    const macLength = 16;

    final nonce = ciphertext.sublist(0, nonceLength);
    final encryptedData =
        ciphertext.sublist(nonceLength, ciphertext.length - macLength);
    final macBytes = ciphertext.sublist(ciphertext.length - macLength);

    final secretBox = SecretBox(
      encryptedData,
      nonce: nonce,
      mac: Mac(macBytes),
    );

    final secretKey = SecretKey(dek);
    final decrypted = await _cipher.decrypt(
      secretBox,
      secretKey: secretKey,
    );

    return Uint8List.fromList(decrypted);
  }

  /// Encrypt a string and return base64-encoded ciphertext.
  Future<String> encryptString({
    required String plaintext,
    required Uint8List dek,
  }) async {
    final plaintextBytes = Uint8List.fromList(utf8.encode(plaintext));
    final encrypted = await encryptContent(plaintext: plaintextBytes, dek: dek);
    return base64Encode(encrypted);
  }

  /// Decrypt base64-encoded ciphertext to string.
  Future<String> decryptString({
    required String ciphertext,
    required Uint8List dek,
  }) async {
    final ciphertextBytes = base64Decode(ciphertext);
    final decrypted =
        await decryptContent(ciphertext: ciphertextBytes, dek: dek);
    return utf8.decode(decrypted);
  }

  // ============================================================
  // KEY VERIFICATION
  // ============================================================

  /// Generate verification hash for VRK.
  ///
  /// Used to verify that the passcode is correct without storing the key.
  Future<Uint8List> generateKeyVerification(Uint8List vaultRootKey) async {
    final message = utf8.encode('VAULTNBINDER_KEY_VERIFICATION_V1');
    final combined = Uint8List.fromList([...vaultRootKey, ...message]);

    final hash = await _hash.hash(combined);
    return Uint8List.fromList(hash.bytes);
  }

  /// Verify VRK against stored verification hash.
  Future<bool> verifyKey({
    required Uint8List vaultRootKey,
    required Uint8List storedVerification,
  }) async {
    final computed = await generateKeyVerification(vaultRootKey);

    // Use constant-time comparison
    if (computed.length != storedVerification.length) return false;

    var result = 0;
    for (var i = 0; i < computed.length; i++) {
      result |= computed[i] ^ storedVerification[i];
    }
    return result == 0;
  }

  // ============================================================
  // STREAMING ENCRYPTION (for large files)
  // ============================================================

  /// Chunk size for streaming encryption (1MB).
  static const int chunkSize = 1024 * 1024;

  /// Encrypt a large file in chunks.
  ///
  /// Uses XChaCha20-Poly1305 with a unique nonce per chunk.
  /// Format: [4-byte chunk count][chunk1][chunk2]...
  /// Each chunk: [24-byte nonce][ciphertext][16-byte mac]
  Future<Uint8List> encryptFileStreaming({
    required Uint8List plaintext,
    required Uint8List dek,
  }) async {
    final secretKey = SecretKey(dek);
    final chunks = <Uint8List>[];
    final numChunks = (plaintext.length / chunkSize).ceil();

    // Add chunk count header (4 bytes, big endian)
    final header = Uint8List(4);
    header[0] = (numChunks >> 24) & 0xFF;
    header[1] = (numChunks >> 16) & 0xFF;
    header[2] = (numChunks >> 8) & 0xFF;
    header[3] = numChunks & 0xFF;
    chunks.add(header);

    // Encrypt each chunk
    for (var i = 0; i < numChunks; i++) {
      final start = i * chunkSize;
      final end = (start + chunkSize > plaintext.length)
          ? plaintext.length
          : start + chunkSize;
      final chunk = plaintext.sublist(start, end);

      final secretBox = await _cipher.encrypt(
        chunk,
        secretKey: secretKey,
      );

      // Combine nonce + ciphertext + mac for this chunk
      final encryptedChunk = Uint8List.fromList([
        ...secretBox.nonce,
        ...secretBox.cipherText,
        ...secretBox.mac.bytes,
      ]);
      chunks.add(encryptedChunk);
    }

    // Combine all chunks
    final totalLength = chunks.fold<int>(0, (sum, c) => sum + c.length);
    final result = Uint8List(totalLength);
    var offset = 0;
    for (final chunk in chunks) {
      result.setRange(offset, offset + chunk.length, chunk);
      offset += chunk.length;
    }

    return result;
  }

  /// Decrypt a file that was encrypted with streaming encryption.
  Future<Uint8List> decryptFileStreaming({
    required Uint8List ciphertext,
    required Uint8List dek,
  }) async {
    const nonceLength = 24;
    const macLength = 16;

    final secretKey = SecretKey(dek);

    // Read chunk count from header
    final numChunks = (ciphertext[0] << 24) |
        (ciphertext[1] << 16) |
        (ciphertext[2] << 8) |
        ciphertext[3];

    final decryptedChunks = <Uint8List>[];
    var offset = 4; // Skip header

    // Decrypt each chunk
    for (var i = 0; i < numChunks; i++) {
      // Find chunk boundaries
      // Each encrypted chunk = nonce (24) + ciphertext (variable) + mac (16)
      // We need to figure out the ciphertext length
      // For all chunks except the last: original size = chunkSize
      // For the last chunk: it might be smaller

      final nonce = ciphertext.sublist(offset, offset + nonceLength);
      offset += nonceLength;

      // Calculate expected ciphertext length for this chunk
      // We need to find where the MAC starts
      // Since we don't know the original plaintext length per chunk,
      // we need to calculate based on the overhead
      // Total encrypted chunk overhead = nonce (24) + mac (16) = 40 bytes

      // Find next chunk start or end of data
      int chunkCiphertextLength;
      if (i < numChunks - 1) {
        // Not the last chunk - full chunk size
        chunkCiphertextLength = chunkSize;
      } else {
        // Last chunk - calculate remaining
        final remainingBytes = ciphertext.length - offset - macLength;
        chunkCiphertextLength = remainingBytes;
      }

      final encryptedData =
          ciphertext.sublist(offset, offset + chunkCiphertextLength);
      offset += chunkCiphertextLength;

      final macBytes = ciphertext.sublist(offset, offset + macLength);
      offset += macLength;

      final secretBox = SecretBox(
        encryptedData,
        nonce: nonce,
        mac: Mac(macBytes),
      );

      final decrypted = await _cipher.decrypt(
        secretBox,
        secretKey: secretKey,
      );

      decryptedChunks.add(Uint8List.fromList(decrypted));
    }

    // Combine all decrypted chunks
    final totalLength =
        decryptedChunks.fold<int>(0, (sum, c) => sum + c.length);
    final result = Uint8List(totalLength);
    var resultOffset = 0;
    for (final chunk in decryptedChunks) {
      result.setRange(resultOffset, resultOffset + chunk.length, chunk);
      resultOffset += chunk.length;
    }

    return result;
  }

  // ============================================================
  // UTILITY
  // ============================================================

  /// Generate random bytes.
  Uint8List randomBytes(int length) {
    final bytes = List<int>.generate(length, (_) => SecureRandom.defaultRandom.nextInt(256));
    return Uint8List.fromList(bytes);
  }

  /// Generate a random UUID-like string.
  String generateId() {
    final bytes = randomBytes(16);
    // Format as UUID
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
