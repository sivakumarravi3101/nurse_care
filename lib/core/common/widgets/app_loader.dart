import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AppLoader extends StatelessWidget {
  final String animation;
  final double width;
  final double height;
  const AppLoader({
    super.key,
    required this.animation,
    this.width = 200,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    final animeaload = animation ?? "";
    if (animation == null || animeaload.isEmpty) {
      return CircularProgressIndicator(color: Colors.white, strokeWidth: 2);
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // A medical-themed pulse or heart animation
          Lottie.asset(
            animation,
            width: width,
            height: height,
            repeat: true, // Keep it looping
          ),

          // if (animation != null) ...[
          //   const SizedBox(height: 16),
          //   Text(
          //     animation ?? "",
          //     style: const TextStyle(
          //       fontSize: 16,
          //       color: Colors.blueGrey,
          //       fontWeight: FontWeight.w500,
          //     ),
          //   ),
          // ],
        ],
      ),
    );
  }
}
