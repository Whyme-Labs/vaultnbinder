import 'dart:convert';
import 'dart:typed_data';

import 'package:bip39/bip39.dart' as bip39;
import 'package:cryptography/cryptography.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed25519;

/// Service for seed phrase generation and key derivation.
///
/// Implements BIP39 mnemonic generation and derives all cryptographic keys
/// from a single seed phrase using HKDF with domain separation.
class SeedPhraseService {
  // Domain separation strings for key derivation
  static const String _vrkDomain = 'vaultnbinder/vrk/v1';
  static const String _vaultIdDomain = 'vaultnbinder/vault-id/v1';
  static const String _authKeyDomain = 'vaultnbinder/auth/v1';

  /// Generate a new 24-word BIP39 mnemonic.
  String generateMnemonic() {
    return bip39.generateMnemonic(strength: 256); // 24 words
  }

  /// Validate a mnemonic phrase.
  bool validateMnemonic(String mnemonic) {
    return bip39.validateMnemonic(mnemonic);
  }

  /// Convert mnemonic to seed bytes (64 bytes).
  Uint8List mnemonicToSeed(String mnemonic, {String passphrase = ''}) {
    return Uint8List.fromList(bip39.mnemonicToSeed(mnemonic, passphrase: passphrase));
  }

  /// Derive all keys from a seed phrase.
  ///
  /// Returns a [DerivedKeys] object containing:
  /// - Vault Root Key (VRK) for encrypting data
  /// - Vault ID for server identification
  /// - Auth key pair for challenge-response authentication
  Future<DerivedKeys> deriveKeysFromMnemonic(String mnemonic) async {
    if (!validateMnemonic(mnemonic)) {
      throw ArgumentError('Invalid mnemonic phrase');
    }

    final seed = mnemonicToSeed(mnemonic);
    return deriveKeysFromSeed(seed);
  }

  /// Derive all keys from a seed (64 bytes).
  Future<DerivedKeys> deriveKeysFromSeed(Uint8List seed) async {
    // Derive Vault Root Key using HKDF
    final vrk = await _deriveKey(seed, _vrkDomain, 32);

    // Derive Vault ID (deterministic hash of VRK)
    final vaultId = await _deriveVaultId(vrk);

    // Derive Auth Key Pair (Ed25519)
    final authKeyPair = await _deriveAuthKeyPair(seed);

    return DerivedKeys(
      vaultRootKey: vrk,
      vaultId: vaultId,
      authKeyPair: authKeyPair,
    );
  }

  /// Derive a key using HKDF with domain separation.
  Future<Uint8List> _deriveKey(
    Uint8List seed,
    String domain,
    int length,
  ) async {
    final hkdf = Hkdf(
      hmac: Hmac.sha256(),
      outputLength: length,
    );

    final derivedKey = await hkdf.deriveKey(
      secretKey: SecretKey(seed),
      info: utf8.encode(domain),
      nonce: Uint8List(0), // No salt needed, domain provides separation
    );

    return Uint8List.fromList(await derivedKey.extractBytes());
  }

  /// Derive vault ID from VRK using Blake2b.
  Future<String> _deriveVaultId(Uint8List vrk) async {
    final blake2b = Blake2b();
    final hash = await blake2b.hash(
      [...vrk, ...utf8.encode(_vaultIdDomain)],
    );

    // Use first 16 bytes as UUID-like identifier
    final bytes = hash.bytes.sublist(0, 16);
    return _bytesToUuid(Uint8List.fromList(bytes));
  }

  /// Derive Ed25519 key pair for authentication.
  Future<AuthKeyPair> _deriveAuthKeyPair(Uint8List seed) async {
    // Derive 32-byte seed for Ed25519
    final authSeed = await _deriveKey(seed, _authKeyDomain, 32);

    // Generate Ed25519 key pair from seed
    final privateKey = ed25519.newKeyFromSeed(authSeed);
    final publicKey = ed25519.public(privateKey);

    return AuthKeyPair(
      privateKey: Uint8List.fromList(privateKey.bytes),
      publicKey: Uint8List.fromList(publicKey.bytes),
    );
  }

  /// Sign a message with the auth private key.
  Uint8List signMessage(Uint8List message, Uint8List privateKeyBytes) {
    final privateKey = ed25519.PrivateKey(privateKeyBytes);
    final signature = ed25519.sign(privateKey, message);
    return Uint8List.fromList(signature);
  }

  /// Verify a signature with the auth public key.
  bool verifySignature(
    Uint8List message,
    Uint8List signature,
    Uint8List publicKeyBytes,
  ) {
    final publicKey = ed25519.PublicKey(publicKeyBytes);
    return ed25519.verify(publicKey, message, signature);
  }

  /// Convert 16 bytes to a UUID string format.
  String _bytesToUuid(Uint8List bytes) {
    assert(bytes.length == 16);
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// Get individual words from a mnemonic for verification.
  List<String> getWords(String mnemonic) {
    return mnemonic.split(' ');
  }

  /// Get a random subset of word indices for verification.
  List<int> getVerificationIndices(int count, {int total = 24}) {
    final indices = List<int>.generate(total, (i) => i);
    indices.shuffle();
    return indices.take(count).toList()..sort();
  }

  /// Derive only auth keys from a mnemonic (for vault upgrades).
  ///
  /// Used when upgrading a legacy vault that already has a VRK.
  /// Only derives the auth key pair without touching the VRK.
  Future<AuthKeyPair> deriveAuthKeysFromMnemonic(String mnemonic) async {
    if (!validateMnemonic(mnemonic)) {
      throw ArgumentError('Invalid mnemonic phrase');
    }

    final seed = mnemonicToSeed(mnemonic);
    return _deriveAuthKeyPair(seed);
  }

  /// Encrypt an existing VRK with a seed-derived key for backup.
  ///
  /// This allows the seed phrase to recover a legacy vault's VRK.
  Future<Uint8List> encryptVrkForBackup(
    Uint8List vrk,
    String mnemonic,
  ) async {
    final seed = mnemonicToSeed(mnemonic);
    // Derive a separate key for VRK encryption (not the VRK itself)
    final encryptionKey = await _deriveKey(seed, 'vaultnbinder/vrk-backup/v1', 32);

    // Use AES-GCM to encrypt the VRK
    final algorithm = AesGcm.with256bits();
    final secretKey = SecretKey(encryptionKey);
    final nonce = algorithm.newNonce();

    final secretBox = await algorithm.encrypt(
      vrk,
      secretKey: secretKey,
      nonce: nonce,
    );

    // Return nonce + ciphertext + mac concatenated
    return Uint8List.fromList([
      ...nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);
  }

  /// Decrypt a backup-encrypted VRK using the seed phrase.
  Future<Uint8List> decryptVrkFromBackup(
    Uint8List encryptedVrk,
    String mnemonic,
  ) async {
    final seed = mnemonicToSeed(mnemonic);
    final encryptionKey = await _deriveKey(seed, 'vaultnbinder/vrk-backup/v1', 32);

    final algorithm = AesGcm.with256bits();
    final secretKey = SecretKey(encryptionKey);

    // Parse nonce (12 bytes), ciphertext, and mac (16 bytes)
    final nonce = encryptedVrk.sublist(0, 12);
    final cipherText = encryptedVrk.sublist(12, encryptedVrk.length - 16);
    final mac = Mac(encryptedVrk.sublist(encryptedVrk.length - 16));

    final secretBox = SecretBox(cipherText, nonce: nonce, mac: mac);
    final decrypted = await algorithm.decrypt(secretBox, secretKey: secretKey);

    return Uint8List.fromList(decrypted);
  }
}

/// Container for all derived keys.
class DerivedKeys {
  /// The Vault Root Key (32 bytes) used to encrypt all data.
  final Uint8List vaultRootKey;

  /// The deterministic vault ID derived from the VRK.
  final String vaultId;

  /// The Ed25519 key pair for authentication.
  final AuthKeyPair authKeyPair;

  const DerivedKeys({
    required this.vaultRootKey,
    required this.vaultId,
    required this.authKeyPair,
  });
}

/// Ed25519 key pair for authentication.
class AuthKeyPair {
  /// The private key (64 bytes - seed + public key).
  final Uint8List privateKey;

  /// The public key (32 bytes).
  final Uint8List publicKey;

  const AuthKeyPair({
    required this.privateKey,
    required this.publicKey,
  });
}
