import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/navigate_map/model/pharmacy_model.dart';

abstract class CoreUtils {
  static Widget buttonLoader(BuildContext context) {
    return SizedBox(
      width: context.width,
      height: 50,
      child: Lottie.asset(
        Media.buttonLoader,
        delegates: LottieDelegates(
          values: [
            ValueDelegate.color(const [
              'è·¯å¾„',
              'è·¯å¾„',
              'Gradient Stroke 1',
            ], value: Colors.white),
          ],
        ),
      ),
    );
  }

  // Reusable AlertDialog
  static Future<void> showProfileIncompleteDialog(
    BuildContext context, {
    String title = "Complete Your Profile",
    String message = "Please complete your profile to continue using the app.",
    String confirmText = "Go to Profile",
    String cancelText = "Later",
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // force the user to pick
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.person, color: Colors.teal, size: 28),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.teal[800],
                  ),
                ),
              ),
            ],
          ),
          content: Text(message, style: const TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (onCancel != null) onCancel();
              },
              child: Text(
                cancelText,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                if (onConfirm != null) onConfirm();
              },
              child: Text(confirmText, style: TextStyles.toastText),
            ),
          ],
        );
      },
    );
  }

  // Existing toast method
  static void showtoast(
    BuildContext context,
    String content,
    Color backgroundColor, {
    int? seconds,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(content, style: TextStyle(color: Colors.white)),
        backgroundColor: backgroundColor,
        duration: Duration(seconds: seconds ?? 2),
      ),
    );
  }

  static Widget buildInfoPlaceholder(String message, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  static String formatDateTime(DateTime dt) {
    return DateFormat("dd MMM  hh:mm a").format(dt);
  }

  static String formatDate(DateTime dt) {
    return DateFormat("dd MMM  yyyy").format(dt);
  }

  static String formatTime(DateTime dt) {
    return DateFormat("hh:mm a").format(dt);
  }

  static Future<String?> showStringInputDialog({
    required BuildContext context,
    required String title,
    required String hintText,
    String? initialValue,
    TextEditingController? textController, // Used for 'Edit' mode
    required Function(String value) onSave,
  }) {
    TextEditingController textController = TextEditingController(
      text: initialValue,
    );

    return showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: hintText,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              // Optional: Allows pressing 'Enter' to submit/save
              if (value.isNotEmpty) {
                onSave(value);
                Navigator.of(dialogContext).pop(value);
              }
            },
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('CANCEL'),
              onPressed: () {
                Navigator.of(dialogContext).pop(null);
              },
            ),

            // 2. SAVE/ADD/UPDATE BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsTheme.elevatedButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(8),
                ),
                minimumSize: Size(context.width * 0.8, 40),
              ),
              child: Text(
                initialValue == null ? 'ADD' : 'UPDATE',
                style: const TextStyle(color: Colors.white),
              ),
              onPressed: () {
                final String newString = textController.text.trim();

                if (newString.isNotEmpty) {
                  onSave(newString);
                  Navigator.of(dialogContext).pop(newString);
                } else {
                  // You can add simple inline validation here (e.g., a Toast or Snackbar)
                  // For simplicity, we'll just not close the dialog if empty.
                }
              },
            ),
          ],
        );
      },
    );
  }
}
