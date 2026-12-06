import 'package:flutter/foundation.dart';

abstract class ApiConfig {

  static String get baseUrl {
    final host = (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? '10.0.2.2'
        : '127.0.0.1';
    return 'http://$host:8000/my-api/';
  }


  static const String devToken = '';
}
