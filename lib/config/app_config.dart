import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get baseUrl => 'http://103.103.22.7:8083';
  static int get apiTimeout => int.parse(dotenv.env['API_TIMEOUT'] ?? '30000');
  static String get appName => dotenv.env['APP_NAME'] ?? 'GOKU';
}
