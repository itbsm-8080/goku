import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:platform_device_id/platform_device_id.dart';
import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';
import 'package:location/location.dart';
import 'config/app_config.dart';

class SecurityCheck {
  static Future<bool> isDeviceCompromised() async {
    try {
      bool isJailbroken = await FlutterJailbreakDetection.jailbroken;
      bool isDeveloperMode = await FlutterJailbreakDetection.developerMode;

      if (isJailbroken || isDeveloperMode) {
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> isMockLocationActive() async {
    try {
      Location location = Location();

      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return false;
      }

      LocationData locationData = await location.getLocation();

      bool isMock = locationData.isMock ?? false;

      if (isMock) {
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> logViolation(String nama, String cabang, String violationType, String details) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? email = prefs.getString('email');
      String? karNama = prefs.getString('nama');
      String? karCabang = prefs.getString('cabang');

      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String deviceId = await _getDeviceId();

      final logData = {
        "nama": karNama ?? nama,
        "cabang": karCabang ?? cabang,
        "event": "SECURITY_VIOLATION_$violationType",
        "detail": "$violationType: $details | Email: $email | Device: $deviceId | AppVersion: ${packageInfo.version}"
      };

      await http.post(
        Uri.parse("${AppConfig.baseUrl}/log"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(logData),
      ).timeout(Duration(seconds: 5));
    } catch (e) {}
  }

  static Future<String> _getDeviceId() async {
    try {
      return await PlatformDeviceId.getDeviceId ?? 'UNKNOWN';
    } catch (e) {
      return 'UNKNOWN';
    }
  }

  static Future<bool> performSecurityCheck(BuildContext context) async {
    List<String> violations = [];

    bool isJailbroken = await FlutterJailbreakDetection.jailbroken;
    if (isJailbroken) {
      violations.add('JAILBROKEN');
      await logViolation('UNKNOWN', 'UNKNOWN', 'JAILBROKEN', 'Device is rooted/jailbroken');
    }

    bool isDeveloperMode = await FlutterJailbreakDetection.developerMode;
    if (isDeveloperMode) {
      violations.add('DEVELOPER_MODE');
      await logViolation('UNKNOWN', 'UNKNOWN', 'DEVELOPER_MODE', 'Developer mode is enabled');
    }

    bool isMockActive = await isMockLocationActive();
    if (isMockActive) {
      violations.add('MOCK_LOCATION');
      await logViolation('UNKNOWN', 'UNKNOWN', 'MOCK_LOCATION', 'Mock location is active');
    }

    if (violations.isNotEmpty) {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text(
                'Peringatan Keamanan',
                style: TextStyle(color: Colors.red),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aplikasi tidak dapat digunakan karena terdeteksi:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (isJailbroken)
                    const Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text('• Device dalam keadaan rooted / jailbreak'),
                    ),
                  if (isDeveloperMode)
                    const Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text('• Developer Options sedang aktif'),
                    ),
                  if (isMockActive)
                    const Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text('• Penggunaan fake GPS / mock location aktif terdeteksi'),
                    ),
                  const SizedBox(height: 24),
                  const Text(
                    'Untuk menggunakan aplikasi, harap:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (isDeveloperMode)
                    const Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text('• Matikan Developer Options di pengaturan HP'),
                    ),
                  if (isJailbroken)
                    const Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text('• Uninstall aplikasi root / kembalikan ke firmware original'),
                    ),
                  if (isMockActive)
                    const Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text('• Matikan aplikasi Fake GPS / Mock Location'),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    exit(0);
                  },
                  child: const Text('Tutup Aplikasi'),
                ),
              ],
            );
          },
        );
      }
      return false;
    }

    return true;
  }
}