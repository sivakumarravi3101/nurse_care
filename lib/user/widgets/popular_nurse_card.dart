import 'package:flutter/material.dart';
import 'package:nurse_care/core/res/media.dart';

class PopularNurseCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190, // Fixed width for horizontal scrolling
      margin: EdgeInsets.only(right: 16, bottom: 10, top: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image & Badge Stack
          Stack(
            children: [
              // The Teal Background Circle/Shape
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Color(0xFF00B5AD),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              // Nurse Image
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    Media.nurse_1,
                    height: 130,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              // Heart Icon
              Positioned(
                top: 10,
                left: 10,
                child: Icon(Icons.favorite, color: Colors.red, size: 22),
              ),
              // Rating Badge
              Positioned(
                bottom: 10,
                left: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 14),
                      SizedBox(width: 4),
                      Text(
                        "4.5",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          // 2. Nurse Name
          Text(
            "Louise Henry",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),

          // 3. Nurse Role
          Text(
            "Nurse (RN)",
            style: TextStyle(
              color: Color(0xFF00B5AD),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),

          Spacer(),

          // 4. Price and Action Arrow
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: "₹50",
                    ), // Updated to Pondicherry/India context
                    TextSpan(
                      text: " /hr",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF00B5AD),
                size: 24,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
