import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:nurse_care/core/res/media.dart'; // Import the package

class NoInternetConnection extends StatelessWidget {
  const NoInternetConnection({
    super.key,
    required this.onPressed,
    this.isAppBar = true,
  });

  final bool isAppBar;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Lottie.asset(
                Media.noInternet,
                width: 280,
                height: 280,
                repeat: true, // Keep it looping
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'No Internet Connection',
              style: TextStyle(
                fontFamily: "Poppins",
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'You’re Offline. Take a deep breath and be present.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontFamily: "Montserrat",
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'And Please check your internet connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontFamily: "Montserrat",
              ),
            ),

            const SizedBox(height: 40),

            // 2. Modern Styled Retry Button
            // SizedBox(
            //   width: double.infinity,
            //   height: 50,
            //   child: ElevatedButton(
            //     // style: ElevatedButton.styleFrom(
            //     //   backgroundColor:
            //     //       Colors.blueAccent, // Use your app's theme color
            //     //   shape: RoundedRectangleBorder(
            //     //     borderRadius: BorderRadius.circular(12),
            //     //   ),
            //     // ),
            //     onPressed: onPressed,
            //     child: const Text(
            //       'Retry',
            //       style: TextStyle(
            //         fontSize: 16,
            //         fontWeight: FontWeight.w600,
            //         color: Colors.white,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
