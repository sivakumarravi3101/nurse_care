class CloudinaryResponse {
  final String publicId;
  final String secureUrl;
  final String format;
  final int bytes;
  final String displayName;

  CloudinaryResponse({
    required this.publicId,
    required this.secureUrl,
    required this.format,
    required this.bytes,
    required this.displayName,
  });

  factory CloudinaryResponse.fromJson(Map<String, dynamic> json) {
    return CloudinaryResponse(
      publicId: json['public_id'] as String? ?? 'N/A',
      secureUrl: json['secure_url'] as String? ?? 'N/A',
      format: json['format'] as String? ?? 'N/A',
      bytes: json['bytes'] as int? ?? 0,
      displayName: json['display_name'] as String? ?? 'N/A',
    );
  }
}
