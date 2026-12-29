import 'package:flutter/material.dart';

class CategorySection extends StatelessWidget {
  final List<Map<String, dynamic>> categories = [
    {'name': 'Elderly Care', 'icon': Icons.elderly},
    {'name': 'Post-Op', 'icon': Icons.healing},
    {'name': 'Baby Care', 'icon': Icons.child_care},
    {'name': 'Physio', 'icon': Icons.accessibility_new},
    {'name': 'Injections', 'icon': Icons.vaccines},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            "Categories",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(left: 20),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Container(
                width: 80,
                margin: EdgeInsets.only(right: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      categories[index]['icon'],
                      color: Colors.teal,
                      size: 30,
                    ),
                    SizedBox(height: 8),
                    Text(
                      categories[index]['name'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
