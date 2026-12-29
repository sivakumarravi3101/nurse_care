import 'package:flutter/material.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';

class CategoryList<T> extends StatefulWidget {
  final String? hintText;
  final List<T>? data;
  final ValueChanged<T>? onChanged;
  final String? Function(T?)? validator;
  final Icon? prefixIcon;
  final FocusNode? categoryFocus;
  final FocusNode? nextFocus;
  final String? fieldImage;
  final T? value;
  final bool isPrefix;
  final bool isTamil;
  final double radius;
  const CategoryList({
    super.key,
    required this.hintText,
    required this.data,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.fieldImage,
    this.value,
    this.isPrefix = true,
    this.categoryFocus,
    this.nextFocus,
    this.isTamil = false,
    this.radius = 20,
  });

  @override
  State<CategoryList<T>> createState() => _NurseCategoryState<T>();
}

class _NurseCategoryState<T> extends State<CategoryList<T>> {
  T? genderValue;
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      focusNode: widget.categoryFocus,
      value: widget.value,
      decoration: InputDecoration(
        prefixIcon: widget.prefixIcon,
        prefix:
            widget.isPrefix
                ? Container(
                  child: Image.asset(
                    widget.fieldImage ?? Media.nurseNotFound,
                    width: 20,
                    height: 20,
                    color: ColorsTheme.layoutTheme,
                  ),
                )
                : SizedBox(),
        hintText: widget.hintText,
        hintStyle: TextStyle(),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
            width: 2,
            strokeAlign: 2,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: Colors.grey.shade400,
            width: 2,
            strokeAlign: 2,
          ),
        ),
      ),
      validator: widget.validator,
      items:
          widget.data?.map((p) {
            return DropdownMenuItem<T>(
              value: p,
              child:
                  widget.isTamil
                      ? Text(
                        p is CareType
                            ? p.title.toTamil() ?? ''
                            : p.toString().split('.').last.genderToTamil(),
                        style: TextStyle(),
                      )
                      : Text(
                        p is CareType
                            ? p.title ?? ''
                            : p.toString().split('.').last,
                      ),
            );
          }).toList(),
      onChanged: (value) {
        setState(() {
          genderValue = value;
        });
        if (widget.onChanged != null && value != null) {
          widget.onChanged!(value);
        }
        FocusScope.of(context).requestFocus(widget.nextFocus);
      },
    );
  }
}

class Calender extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime?) onDateSelected;
  final DateTime? selectedDate;
  final double? radius;
  final double? height;
  final bool isNotShownDate;
  const Calender({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onDateSelected,
    required this.selectedDate,
    this.radius = 120,
    this.height = 54,
    this.isNotShownDate = false,
  });

  @override
  State<Calender> createState() => _CalenderState();
}

class _CalenderState extends State<Calender> {
  DateTime currentTime = DateTime.now();
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final getDate = await showDatePicker(
          context: context,
          firstDate: widget.startDate!,
          lastDate: widget.endDate!,
        );
        widget.onDateSelected(getDate);
      },
      child: Container(
        height: widget.height,
        padding: EdgeInsets.all(4),
        width: MediaQuery.of(context).size.width / 2.4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius ?? 120),
          color: Colors.transparent,
          border: Border.all(
            color: Colors.grey.shade300,
            width: 2,
            strokeAlign: 2,
          ),
        ),

        child: Row(
          spacing: 16,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Icon(
                Icons.calendar_month,
                size: 20,
                color: ColorsTheme.layoutTheme,
              ),
            ),
            Expanded(
              child: Text(
                widget.selectedDate != null
                    ? "${widget.selectedDate!.day}/${widget.selectedDate!.month}/${widget.selectedDate!.year}"
                    : widget.isNotShownDate
                    ? ""
                    : "${currentTime.day}/${currentTime.month}/${currentTime.year}",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookTimePicker extends StatefulWidget {
  final TimeOfDay? time;
  final Function(TimeOfDay?) selectedTime;
  final TimeOfDay? selectTime;

  const BookTimePicker({
    super.key,
    required this.time,
    required this.selectedTime,
    required this.selectTime,
  });

  @override
  State<BookTimePicker> createState() => _BookTimePickerState();
}

class _BookTimePickerState extends State<BookTimePicker> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final getTime = await showTimePicker(
          context: context,
          initialTime: widget.time ?? TimeOfDay.now(),
        );
        if (getTime != null) {
          widget.selectedTime(getTime);
        }
      },
      child: Container(
        height: 54,
        //width: MediaQuery.of(context).size.width / 2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(60),
          color: Colors.transparent,
          border: Border.all(color: Colors.grey.shade500, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(Icons.alarm_outlined),
            Text(
              formatTime(widget.selectTime ?? TimeOfDay.now()),
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return "$hour:$minute $period";
  }
}

extension TamilTransliteration on String {
  String toTamil() {
    // A simple map for common app words or known names
    const map = {
      'Homecare': 'வீட்டு பராமரிப்பு',
      'Elderlycare': 'முதியோர் பராமரிப்பு',
      'Generalnursing': 'பொது நர்சிங்',
      'Post-Operativecare': 'அறுவை சிகிச்சைக்குப்\n பிந்தைய பராமரிப்பு',
      'CriticalCare(ICUatHome)': 'கிரிட்டிகல் கேர்(ICUatHome)',
      'WoundDressing&Injection': 'காயம் மற்றும் \nஊசி பராமரிப்பு',
      'PhysiotherapySupport': 'பிசியோதெரபி பராமரிப்பு',
      'Maternity&NewBornCare': 'மகப்பேறு & புதிதாகப்\n பிறந்த பராமரிப்பு',
      'Childcare': 'குழந்தை பராமரிப்பு',
      'Male': 'ஆண்',
      'Female': 'பெண்',
      'Others': 'மற்றவர்கள்',
      'accepted_by_nurse': 'செவிலியர் ஏற்றுக்கொண்டார்',
    };
    return map[this] ?? this; // Returns Tamil if found, else original
  }
}

extension GenderTamilTransliteration on String {
  String genderToTamil() {
    // A simple map for common app words or known names
    const map = {'Male': 'ஆண்', 'Female': 'பெண்', 'Others': 'மற்றவர்'};
    return map[this] ?? this; // Returns Tamil if found, else original
  }
}

Map<String, Color> careTypeColors = {
  'Homecare': const Color(0xFF4DB6AC), // soft teal
  'Elderlycare': const Color(0xFF81C784), // calming green
  'Generalnursing': const Color(0xFF64B5F6), // medical blue
  'Post-Operativecare': const Color(0xFFFFB74D), // warm recovery orange
  'CriticalCare(ICUatHome)': const Color(0xFFE57373), // alert red
  'WoundDressing&Injection': const Color(0xFF9575CD), // clinical purple
  'PhysiotherapySupport': const Color(0xFFFF8A65), // energetic coral
  'Maternity&NewBornCare': const Color(0xFFF48FB1), // soft pink
  'Childcare': const Color(0xFFFFD54F), // cheerful yellow
};
Map<String, IconData> careIcons = {
  'Homecare': Icons.home_work_outlined,
  'Elderlycare': Icons.elderly_outlined,
  'Generalnursing': Icons.medical_services_outlined,
  'Post-Operativecare': Icons.bed_outlined,
  'CriticalCare(ICUatHome)': Icons.monitor_heart_outlined,
  'WoundDressing&Injection': Icons.vaccines_outlined,
  'PhysiotherapySupport': Icons.accessibility_new_outlined,
  'Maternity&NewBornCare': Icons.child_care,
  'Childcare': Icons.child_care_outlined,
};
