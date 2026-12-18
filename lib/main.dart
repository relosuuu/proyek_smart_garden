import 'package:flutter/material.dart';
import 'ui_proyek_nya_wok/monitoring_nya.dart';
import 'ui_proyek_nya_wok/repo_kelembapan.dart';
//rombak ulang ui biar fit sama nanda
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Liatin(repository: BacaBohongan()),
    );
  }
}
