import 'package:nurse_care/environment.dart';

//here we have the keys of the cloudinary cloud storage for save the user medical docs
abstract class CloudinaryConst {
  static String CLOUDINARY_CLOUD_NAME = Environment.instance.cloudName;
  static String CLOUDINARY_UPLOAD_PRESET = Environment.instance.uploadPreset;
  static String CLOUDINARY_SECERET_KEY = Environment.instance.secretKey;
  static String CLOUDINARY_KEY = Environment.instance.cloudniaryKey;
  //map api key
  static String apiKey = Environment.instance.ospApiKey;
  static String pharmacy_route = Environment.instance.mapRouteUrl;
}
