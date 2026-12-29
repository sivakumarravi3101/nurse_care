import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/core/style/text.dart';

class TermsConditionPage extends StatelessWidget {
  const TermsConditionPage({super.key});
  static const String path = '/term_condition';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                spacing: 10,
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 50,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white,
                      ),
                      child: Icon(Icons.arrow_back),
                    ),
                  ),
                  SizedBox(width: 60),
                  Expanded(
                    child: Text(
                      'Terms&Condition',
                      style: TextStyles.commonHeading,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
