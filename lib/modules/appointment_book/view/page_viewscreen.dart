import 'package:flutter/material.dart';
import 'package:nurse_care/core/style/text.dart';

class PageViewscreen extends StatelessWidget {
  final String? title, content1, content2, content3;
  final Image? image;
  const PageViewscreen({
    super.key,
    this.title,
    this.content1,
    this.content2,
    this.content3,
    this.image,
  });
  final TextStyle contentStyle = TextStyles.onboardingContents;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(left: 0, right: 2),
        child: Align(
          alignment: Alignment.topCenter,
          child: Column(
            spacing: 30,
            children: [
              Container(
                height: MediaQuery.of(context).size.height / 2,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(65, 165, 175, 1),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(250),
                  ),
                ),
                width: MediaQuery.of(context).size.width,
                child: Center(child: image),
              ),
              Text(title!, style: TextStyles.onboardingHeading),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(content1!, style: contentStyle),
                  Text(content2!, style: contentStyle),
                  Text(content3!, style: contentStyle),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 60);
    var firstControlPoint = Offset(size.width / 2, size.height);
    var firstEndPoint = Offset(size.width, size.height - 60);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
