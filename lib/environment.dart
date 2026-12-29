import 'package:flutter_dotenv/flutter_dotenv.dart';

class Environment {
  final String cloudName;
  final String uploadPreset;
  final String secretKey;
  final String cloudniaryKey;
  final String serviceType;
  final String projectId;
  final String privateKeyId;
  final String privateKey;
  final String clientEmail;
  final String clientId;
  final String authUrl;
  final String tokenUrl;
  final String authProviderUrl;
  final String clientCertUrl;
  final String universeDomain;
  final String scopes;
  final String notificationUrl;
  final String ospApiKey;
  final String mapRouteUrl;
  final String mapDirectionUrl;

  Environment({
    required this.cloudName,
    required this.authProviderUrl,
    required this.authUrl,
    required this.clientCertUrl,
    required this.clientEmail,
    required this.clientId,
    required this.cloudniaryKey,
    required this.mapDirectionUrl,
    required this.mapRouteUrl,
    required this.notificationUrl,
    required this.ospApiKey,
    required this.privateKey,
    required this.privateKeyId,
    required this.projectId,
    required this.scopes,
    required this.secretKey,
    required this.serviceType,
    required this.tokenUrl,
    required this.universeDomain,
    required this.uploadPreset,
  });
  factory Environment.fromJson(Map<String, String> json) {
    return Environment(
      cloudName: json['CLOUD_NAME'] ?? "",
      authProviderUrl: json['AUTH_PROVIDER_URL'] ?? "",
      authUrl: json['AUTH_URI'] ?? "",
      clientCertUrl: json['CLIENT_CERT_URL'] ?? "",
      clientEmail: json['CLIENT_EMAIL'] ?? "",
      clientId: json['CLIENT_ID'] ?? "",
      cloudniaryKey: json['CLOUDINARY_KEY'] ?? "",
      mapDirectionUrl: json['MAP_DIRECTION_URL'] ?? "",
      mapRouteUrl: json['MAP_ROUTE_URL'] ?? "",
      notificationUrl: json['NOTIFICATION_POST_URL'] ?? "",
      ospApiKey: json['OSP_API_KEY'] ?? "",
      privateKey: json['PRIVATE_KEY'] ?? "",
      privateKeyId: json['PRIVATE_KEY_ID'] ?? "",
      projectId: json['PROJECT_ID'] ?? "",
      scopes: json['SCOPES'] ?? "",
      secretKey: json['SECRET_KEY'] ?? "",
      serviceType: json['SERVICE_TYPE'] ?? "",
      tokenUrl: json['TOKEN_URI'] ?? "",
      universeDomain: json['UNIVERSE_DOMAIN'] ?? "",
      uploadPreset: json['UPLOAD_PRESET'] ?? "",
    );
  }
  static late Environment instance;
}
