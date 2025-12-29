import 'dart:typed_data';

/// Represents an encrypted piece of data with its wrapped DEK.
///
/// This is the standard format for storing encrypted objects:
/// - [encryptedContent]: The encrypted data (nonce || ciphertext)
/// - [encryptedDek]: The DEK encrypted with the Vault Root Key
class EncryptedEnvelope {
  /// The encrypted content (includes nonce prefix).
  final Uint8List encryptedContent;

  /// The DEK encrypted with the Vault Root Key.
  final Uint8List encryptedDek;

  const EncryptedEnvelope({
    required this.encryptedContent,
    required this.encryptedDek,
  });

  /// Create from raw bytes with a delimiter.
  factory EncryptedEnvelope.fromBytes(Uint8List bytes) {
    // Format: 4 bytes DEK length + DEK + content
    if (bytes.length < 4) {
      throw ArgumentError('Invalid envelope format');
    }

    final dekLength = (bytes[0] << 24) |
        (bytes[1] << 16) |
        (bytes[2] << 8) |
        bytes[3];

    if (bytes.length < 4 + dekLength) {
      throw ArgumentError('Invalid envelope format');
    }

    final encryptedDek = bytes.sublist(4, 4 + dekLength);
    final encryptedContent = bytes.sublist(4 + dekLength);

    return EncryptedEnvelope(
      encryptedContent: encryptedContent,
      encryptedDek: encryptedDek,
    );
  }

  /// Serialize to bytes.
  Uint8List toBytes() {
    final dekLength = encryptedDek.length;
    final result = Uint8List(4 + dekLength + encryptedContent.length);

    // Write DEK length as 4 bytes
    result[0] = (dekLength >> 24) & 0xFF;
    result[1] = (dekLength >> 16) & 0xFF;
    result[2] = (dekLength >> 8) & 0xFF;
    result[3] = dekLength & 0xFF;

    // Write DEK
    result.setAll(4, encryptedDek);

    // Write content
    result.setAll(4 + dekLength, encryptedContent);

    return result;
  }
}
