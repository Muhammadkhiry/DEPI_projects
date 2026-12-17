import 'package:flutter/material.dart';

class SpecialtiesView extends StatelessWidget {
  const SpecialtiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Specialties')),
      body: const Center(child: Text('Specialties List')),
    );
  }
}
