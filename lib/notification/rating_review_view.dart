import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final String nurseId;
  const ReviewScreen({super.key, required this.nurseId});
  static const String path = "/rating_review";

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() async {
      await ref
          .read(userdetailsProvider.notifier)
          .getPatientById(widget.nurseId ?? "");
    });
  }

  @override
  Widget build(BuildContext context) {
    final nurseProfile = ref.watch(userdetailsProvider);
    final profileImageBase64 = nurseProfile.updateUser?.profileImageUrl;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Rate your Experience"), elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF00B5AD).withOpacity(0.1),
              child:
                  profileImageBase64 != null
                      ? Image.memory(
                        base64Decode(profileImageBase64),
                        fit: BoxFit.cover,
                        // width: 50 * 2,
                        // height: 50 * 2,
                      )
                      : Image.asset(Media.nurseNotFound, scale: 10),
            ),
            SizedBox(height: 20),
            Text(
              "How was your session?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              "Your feedback helps us find the best nurses in Karaikal.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),

            SizedBox(height: 40),

            // Star Rating Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 26),
                Expanded(
                  child: RatingBar.builder(
                    initialRating: 3,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    glow: true,
                    itemSize: 30,
                    itemCount: 5,
                    itemPadding: EdgeInsets.symmetric(horizontal: 12.0),
                    itemBuilder:
                        (context, _) =>
                            Icon(Icons.star, color: Colors.amber, size: 12),
                    onRatingUpdate: (rating) {
                      print(rating);
                    },
                  ),
                ),
              ],
            ),

            SizedBox(height: 30),
            TextField(
              decoration: InputDecoration(
                hintText: "Write a comment (optional)...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              maxLines: 4,
            ),

            Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00B5AD),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  // TODO: Firebase logic to update Popularity Score
                  Navigator.pop(context);
                },
                child: Text(
                  "Submit Review",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
