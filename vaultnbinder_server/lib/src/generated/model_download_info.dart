/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;

/// Information about the AI model download.
abstract class ModelDownloadInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ModelDownloadInfo._({
    required this.url,
    required this.version,
    required this.sizeBytes,
    this.checksum,
  });

  factory ModelDownloadInfo({
    required String url,
    required String version,
    required int sizeBytes,
    String? checksum,
  }) = _ModelDownloadInfoImpl;

  factory ModelDownloadInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return ModelDownloadInfo(
      url: jsonSerialization['url'] as String,
      version: jsonSerialization['version'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      checksum: jsonSerialization['checksum'] as String?,
    );
  }

  /// The URL where the model can be downloaded from
  String url;

  /// Version of the model
  String version;

  /// Size of the model in bytes
  int sizeBytes;

  /// SHA256 checksum for integrity verification (optional)
  String? checksum;

  /// Returns a shallow copy of this [ModelDownloadInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ModelDownloadInfo copyWith({
    String? url,
    String? version,
    int? sizeBytes,
    String? checksum,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ModelDownloadInfo',
      'url': url,
      'version': version,
      'sizeBytes': sizeBytes,
      if (checksum != null) 'checksum': checksum,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ModelDownloadInfo',
      'url': url,
      'version': version,
      'sizeBytes': sizeBytes,
      if (checksum != null) 'checksum': checksum,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ModelDownloadInfoImpl extends ModelDownloadInfo {
  _ModelDownloadInfoImpl({
    required String url,
    required String version,
    required int sizeBytes,
    String? checksum,
  }) : super._(
         url: url,
         version: version,
         sizeBytes: sizeBytes,
         checksum: checksum,
       );

  /// Returns a shallow copy of this [ModelDownloadInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ModelDownloadInfo copyWith({
    String? url,
    String? version,
    int? sizeBytes,
    Object? checksum = _Undefined,
  }) {
    return ModelDownloadInfo(
      url: url ?? this.url,
      version: version ?? this.version,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      checksum: checksum is String? ? checksum : this.checksum,
    );
  }
}
