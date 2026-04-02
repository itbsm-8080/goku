import 'package:flutter/material.dart';
import 'package:goku/aktivasi.dart';
import 'dart:async';
import 'package:platform_device_id/platform_device_id.dart';
import 'package:flutter/services.dart';
import 'package:goku/dashboard.dart';
import 'package:goku/login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:deep_pick/deep_pick.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restart_app/restart_app.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'security_check.dart';
import 'config/app_config.dart';

class Launcher extends StatefulWidget {
  const Launcher({super.key});

  @override
  State<Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<Launcher> {
  static final String oneSignalAppId = "11323f15-e0cb-4832-bf26-4ac28c0eb292";
  String? _email;
  int? _isLoggedIn;
  int? _aktivasi;
  bool _isOnline = true;
  String? _currentAppVersion;
  bool _securityChecked = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _getAppVersion();
    await initPlatformState();
    await _cekLogin();
    await _checkAndUpdateVersion();
    _performSecurityCheckAndLaunch();
  }

  Future<void> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _currentAppVersion = packageInfo.version;
      });
    }
  }

  Future<void> _checkAndUpdateVersion() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedEmail = prefs.getString('email');
    String? savedVersi = prefs.getString('versi');

    if (savedEmail != null && _currentAppVersion != null && savedVersi != _currentAppVersion) {
      bool hasConnection = await _checkInternetConnection();

      if (hasConnection) {
        try {
          final response = await http.post(
            Uri.parse('${AppConfig.baseUrl}/karyawan/update-versi'),
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: {
              "kar_email": savedEmail,
              "versi": _currentAppVersion
            },
          ).timeout(Duration(seconds: 10));

          if (response.statusCode == 200) {
            await prefs.setString('versi', _currentAppVersion!);
          }
        } catch (e) {
        }
      }
    }
  }

  Future<void> initPlatformState() async {
    OneSignal.shared.setAppId(oneSignalAppId);
    OneSignal.shared.promptUserForPushNotificationPermission().then((accepted) {});
  }

  Future<void> _cekLogin() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedEmail = prefs.getString('email');

    bool hasConnection = await _checkInternetConnection();

    if (mounted) {
      setState(() {
        _isOnline = hasConnection;
      });
    }

    if (!hasConnection) {
      _useCachedData(prefs);
      return;
    }

    if (savedEmail == null || savedEmail.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoggedIn = 0;
        });
      }
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/karyawan/checkemail'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"email": savedEmail},
      ).timeout(Duration(seconds: 10));

      if (response.statusCode != 200) {
        _useCachedData(prefs);
        return;
      }

      final result = jsonDecode(response.body);

      if (result['success'] == true && result['data'] != null) {
        final data = result['data'];
        bool isUserRegistered = data['kar_namasingkat'] != null && data['kar_nik'] != null;
        int? statusAktivasi = data['status'] ?? 0;

        int? isLoggedIn;
        if (isUserRegistered) {
          isLoggedIn = 1;
          await _updateCachedData(prefs, data);
        } else {
          isLoggedIn = 0;
          await prefs.clear();
        }

        if (!mounted) return;

        setState(() {
          _email = savedEmail;
          _isLoggedIn = isLoggedIn;
          _aktivasi = statusAktivasi;
        });

        await prefs.setBool('offline_mode', false);

      } else {
        _useCachedData(prefs);
      }
    } catch (e) {
      _useCachedData(prefs);
    }
  }

  Future<void> _updateCachedData(SharedPreferences prefs, dynamic serverData) async {
    try {
      if (serverData['status'] != null) {
        await prefs.setInt('cached_aktivasi', serverData['status']);
      }
      await prefs.setString('last_sync', DateTime.now().toIso8601String());
    } catch (e) {
    }
  }

  void _useCachedData(SharedPreferences prefs) {
    final String? savedEmail = prefs.getString('email');
    final int? cachedAktivasi = prefs.getInt('cached_aktivasi');
    final String? cachedNama = prefs.getString('nama');
    final String? cachedCabang = prefs.getString('cabang');
    final String? cachedJabatan = prefs.getString('jabatan');

    bool hasValidCachedData = savedEmail != null &&
        savedEmail.isNotEmpty &&
        cachedNama != null &&
        cachedNama.isNotEmpty &&
        cachedCabang != null &&
        cachedCabang.isNotEmpty;

    if (hasValidCachedData) {
      if (mounted) {
        setState(() {
          _email = savedEmail;
          _isLoggedIn = 1;
          _aktivasi = cachedAktivasi ?? 1;
        });
      }
      prefs.setBool('offline_mode', true);
    } else {
      if (mounted) {
        setState(() {
          _isLoggedIn = 0;
        });
      }
    }
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final response = await http
          .get(Uri.parse('${AppConfig.baseUrl}/health'))
          .timeout(Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<void> _performSecurityCheckAndLaunch() async {
    await Future.delayed(Duration(milliseconds: 500));

    bool securityPassed = await SecurityCheck.performSecurityCheck(context);

    if (!securityPassed) {
      return;
    }

    if (mounted) {
      setState(() {
        _securityChecked = true;
      });
    }

    await Future.delayed(Duration(seconds: 2));

    if (mounted) {
      if (_isLoggedIn == 1 && _aktivasi == 1) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => Dashboard(isOfflineMode: !_isOnline))
        );
      } else if (_isLoggedIn == 1 && (_aktivasi == 0 || _aktivasi == null)) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => Aktivasi())
        );
      } else {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => Login())
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/bsm.png",
                  height: 80.0,
                  width: 180.0,
                ),
                const SizedBox(height: 20),
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                if (_currentAppVersion != null)
                  Text(
                    "Versi $_currentAppVersion",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
              ],
            ),
          ),
          if (!_isOnline)
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                color: Colors.orange.withOpacity(0.8),
                child: const Text(
                  "Mode Offline - Koneksi Terbatas",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}