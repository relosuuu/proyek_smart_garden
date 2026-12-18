import 'dart:async';
import 'dart:math';
import 'kelembapan.dart';

//nan masukin backend database di sini nyak!
abstract class RepoKelembapan {
  Stream<BacaLembap> readings();
}

class BacaBohongan implements RepoKelembapan {
  final _random = Random();

  @override
  Stream<BacaLembap> readings() async* {
    double value = 55;
    while (true) {
      await Future.delayed(const Duration(seconds: 3));
      value = (value + _random.nextDouble() * 10 - 5).clamp(0.0, 100.0);
      yield BacaLembap(timestamp: DateTime.now(), value: value);
    }
  }
}
//rombak ulang ui biar fit sama nanda