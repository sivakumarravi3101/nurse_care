import 'dart:convert';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;
import 'package:nurse_care/environment.dart';

//used to send the firebase push notification modules
class FCMV1Service {
  // COPY THESE FROM YOUR DOWNLOADED JSON FILE
  static var _serviceAccount = {
    "type": Environment.instance.serviceType,
    "project_id": Environment.instance.projectId,
    "private_key_id": Environment.instance.privateKeyId,
    "private_key": Environment.instance.privateKey,
    "client_email": Environment.instance.clientEmail,
    "client_id": Environment.instance.clientId,
    "auth_uri": Environment.instance.authUrl,
    "token_uri": Environment.instance.tokenUrl,
    "auth_provider_x509_cert_url": Environment.instance.authProviderUrl,
    "client_x509_cert_url": Environment.instance.clientCertUrl,
    "universe_domain": Environment.instance.universeDomain,
  };

  static final _scopes = [Environment.instance.scopes];

  static Future<String> sendNotification({
    required String targetToken,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    String result = "";
    try {
      // 1. Get OAuth2 Client using the Service Account Credentials
      final credentials = auth.ServiceAccountCredentials.fromJson(
        _serviceAccount,
      );
      final client = await auth.clientViaServiceAccount(credentials, _scopes);

      final String url = Environment.instance.notificationUrl;

      // 2. Build the V1 Message Payload
      final message = {
        'message': {
          'token': targetToken,
          'notification': {'title': title, 'body': body},
          // Data is useful for background logic (like 'status': 'rejected')
          'data': {
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            'id': '1',
            'status': 'done',
            ...data?.map((key, value) => MapEntry(key, value.toString())) ?? {},
          },
          'android': {
            'priority': 'high',
            'notification': {
              'channel_id':
                  'high_importance_channel', // Match your local channel ID
              'notification_priority': 'PRIORITY_MAX',
              'sound': 'care_alert',
            },
          },
        },
      };

      // 3. Post to Firebase
      final response = await client.post(
        Uri.parse(url),
        body: jsonEncode(message),
      );

      if (response.statusCode == 200) {
        print("✅ Notification Sent Successfully${response.body} ");
        result = "SUCCESS";
      } else {
        final errorBody = jsonDecode(response.body);
        final errorCode = errorBody['error']?['details']?[0]?['errorCode'];

        if (errorCode == 'UNREGISTERED') {
          print(
            "⚠️ Token is expired. You should remove this token from Firestore.",
          );
          return result = errorCode;
          // Optional: Call a function here to set nurse.deviceToken = null in Firestore
        }
        print("❌ Error: ${response.body}");
      }

      client.close();
    } catch (e) {
      print("🚨 FCM Error: $e");
    }
    return result;
  }
}
