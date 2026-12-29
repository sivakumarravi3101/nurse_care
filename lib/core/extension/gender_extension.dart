import 'package:nurse_care/profile/enums/gender_enum.dart';

extension GenderValue on Gender {
  int get value {
    switch (this) {
      case Gender.Male:
        return 1;
      case Gender.Female:
        return 2;
      case Gender.Others:
        return 0;
    }
  }

  static Gender fromValue(int value) {
    switch (value) {
      case 1:
        return Gender.Male;
      case 2:
        return Gender.Female;
      default:
        return Gender.Others;
    }
  }
}
