import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';

abstract class CustomerSupport {
  static whatsAppurl(String whatsAppNumber) {
    return Uri.parse('https://wa.me/$whatsAppNumber');
  }

  static void openemail(String email) {
    final intent = AndroidIntent(
      action: 'android.intent.action.SENDTO',
      data: Uri.encodeFull('mailto:$email'),
      flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
    );
    intent.launch();
  }

  static void callDailer(String phonenumber) {
    final callintent = AndroidIntent(
      action: 'android.intent.action.DIAL',
      data: Uri(scheme: 'tel', path: phonenumber).toString(),
    );
    callintent.launch();
  }
}
