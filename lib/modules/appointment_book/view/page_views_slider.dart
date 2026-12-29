import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/screen/registeration_page.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/modules/appointment_book/view/page_viewscreen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PageViewsSlider extends StatefulWidget {
  const PageViewsSlider({super.key});
  static const String path = '/onboarding';
  @override
  State<PageViewsSlider> createState() => _PageViewsSliderState();
}

class _PageViewsSliderState extends State<PageViewsSlider> {
  final PageController _controller = PageController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            children: [
              PageViewscreen(
                title: "Welcome to CareConnect",
                content1: "Book trusted home care services",
                content2: "quickly and easily from the comfort",
                content3: "of your home.",
                image: Image.asset(Media.nurse_1),
              ),
              PageViewscreen(
                title: "Choose the Care You Need",
                content1: "Select the type of care that suits",
                content2: "your needs and schedule an",
                content3: "appointment at your convenience.",
                image: Image.asset(Media.nurse_2),
              ),
              PageViewscreen(
                title: "Get Matched with a Nurse",
                content1: "A qualified nurse will be assigned",
                content2: "to provide professional and",
                content3: "compassionate care at home.",
                image: Image.asset(Media.nurse_3, width: 250),
              ),
            ],
          ),
          Container(
            alignment: Alignment(0, 0.75),
            child: SmoothPageIndicator(controller: _controller, count: 3),
          ),
          Positioned(
            bottom: 104,
            right: 50,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    await Appcontext.instance.setHasSeenOnboarding(true);
                    context.go(RegisterationPage.path);
                  },
                  child: Text('Skip'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
