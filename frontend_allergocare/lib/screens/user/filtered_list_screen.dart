import 'package:flutter/material.dart';

class FilteredListScreen extends StatelessWidget {
  final String categoryTitle;
  const FilteredListScreen({super.key, required this.categoryTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(categoryTitle), backgroundColor: Colors.green),
      body: Center(child: Text("Liste des $categoryTitle filtrée par vos allergies")),
    );
  }
}