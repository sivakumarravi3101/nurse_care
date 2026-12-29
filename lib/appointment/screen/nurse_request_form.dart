import 'package:flutter/material.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';

class NurseRequestForm extends StatefulWidget {
  static const String path = '/nurse_request_form';
  const NurseRequestForm({super.key});

  @override
  State<NurseRequestForm> createState() => _NurseBookingState();
}

class _NurseBookingState extends State<NurseRequestForm> {
  DateTime? selectedStartDate;
  DateTime? selectedEndDate;
  TimeOfDay? selectTime;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 20,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  spacing: 90,
                  children: [
                    Icon(Icons.arrow_back),
                    Text('Nurse Request Form'),
                  ],
                ),
                // CategoryList(
                //   hintText: 'type of care',
                //   data: careType,
                //   fieldImage: Media.genderIcon,
                // ),
                // CategoryList(
                //   hintText: 'type of service',
                //   data: careType,
                //   fieldImage: Media.genderIcon,
                // ),
                TextFormField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    hintText: 'Number of Nurse Required',
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start Date'),
                        Calender(
                          startDate: DateTime(2000),
                          endDate: DateTime(2040),
                          onDateSelected: (date) {
                            setState(() {
                              selectedStartDate = date;
                            });
                          },
                          selectedDate: selectedStartDate,
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text('End Date'),
                        Calender(
                          startDate: DateTime(2000),
                          endDate: DateTime(2040),
                          onDateSelected: (date) {
                            setState(() {
                              selectedEndDate = date;
                            });
                          },
                          selectedDate: selectedEndDate,
                        ),
                      ],
                    ),
                  ],
                ),

                BookTimePicker(
                  time: selectTime ?? TimeOfDay.now(),
                  selectedTime: (time) {
                    setState(() {
                      selectTime = time;
                    });
                  },
                  selectTime: selectTime,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
