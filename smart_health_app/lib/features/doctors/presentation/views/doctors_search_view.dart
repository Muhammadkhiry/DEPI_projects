import 'package:flutter/material.dart';

class DoctorsSearchView extends StatelessWidget {
  const DoctorsSearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Doctors')),
      body: const Center(child: Text('Doctors Search')),
    );
  }
}
