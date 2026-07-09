class AppConfig {
  static const String esp32BaseUrl = 'http://192.168.4.1';
  static const int connectionTimeoutSeconds = 5;
  static const int maxRetryAttempts = 3;

  static const String appName = 'SismoDetector';
  static const String apiVersion = 'v1';

  static String get esp32StatusUrl => '$esp32BaseUrl/status';
  static String get esp32ConfigUrl => '$esp32BaseUrl/config';
  static String get esp32ScanUrl => '$esp32BaseUrl/scan';

  static const String jsonStatus = 'status';
  static const String jsonSensorId = 'sensorID';
  static const String jsonWifiConnected = 'wifiConected';
  static const String jsonApIp = 'ap_ip';
}
