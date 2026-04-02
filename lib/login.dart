import 'package:flutter/material.dart';
import 'package:goku/aktivasi.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:platform_device_id/platform_device_id.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'config/app_config.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String? _dbase;
  String? _cabang;
  String? _sales;
  String? _jabatan;
  String? _nm_unit;
  String? _kd_unit;
  String? _deviceId;
  String? _sls_kode;
  String? _kar_nama;
  String? _kar_jabatan;
  String? _kar_nik;
  String? _email;
  String? _appVersi;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _dataLoaded = false;

  _inisialisasi() async {
    String? deviceId;
    try {
      deviceId = await PlatformDeviceId.getDeviceId;
    } on PlatformException {
      deviceId = 'Failed to get deviceId.';
    }

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String versi = packageInfo.version;

    if (!mounted) return;

    setState(() {
      _deviceId = deviceId;
      _appVersi = versi;
    });
  }

  _checkEmail() async {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Mohon masukkan email terlebih dahulu!'),
      ));
      return;
    }

    setState(() {
      _isLoading = true;
      _dataLoaded = false;
    });

    try {
      var response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/karyawan/checkemail"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "email": _emailController.text,
        },
      );

      print("disini" + response.body);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result['success'] == true) {
          final data = result['data'];

          String? slsKode;
          if (data['salesman'] != null && data['salesman'] is List && data['salesman'].isNotEmpty) {
            slsKode = data['salesman'][0]['sls_kode'];
          }

          setState(() {
            _email = _emailController.text;
            _cabang = data['cabang'] ?? 'Tidak ditemukan';
            _jabatan = data['nm_jabat'] ?? 'Tidak ditemukan';
            _sales = data['kar_namasingkat'] ?? 'Tidak ditemukan';
            _dbase = data['dbase'] ?? 'default';
            _nm_unit = data['nm_unit'] ?? '';
            _kd_unit = data['kd_unit'] ?? '';
            _sls_kode = slsKode ?? '';
            _kar_nama = data['kar_namasingkat'] ?? '';
            _kar_nik = data['kar_nik'] ?? '';
            _dataLoaded = true;
          });

          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Colors.green,
            content: Text('Data berhasil ditemukan!'),
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.red,
            content: Text('Error: ${result['message']}'),
          ));
          _clearData();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Email tidak ditemukan!'),
        ));
        _clearData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.red,
        content: Text('Error: $e'),
      ));
      _clearData();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  _clearData() {
    setState(() {
      _cabang = null;
      _jabatan = null;
      _sales = null;
      _dbase = null;
      _nm_unit = null;
      _kd_unit = null;
      _sls_kode = null;
      _kar_nama = null;
      _kar_jabatan = null;
      _kar_nik = null;
      _dataLoaded = false;
    });
  }

  _validasiInput() async {
    if (_formKey.currentState!.validate()) {
      if (!_dataLoaded || _email == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Mohon check email terlebih dahulu!'),
        ));
        return;
      }

      _doRegist(_sales, _cabang, _jabatan, _sls_kode, _kar_nik);
    }
  }

  _doRegist(sales, cabang, jabatan, sls_kode, kar_nik) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/karyawan/registrasi"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "kar_nama": sales,
          "kar_cabang": cabang,
          "kar_jabatan": jabatan,
          "sls_kode": sls_kode,
          "kar_nik": kar_nik,
          "kar_email": _emailController.text,
          "versi": _appVersi
        },
      );

      final output = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString("email", _emailController.text);
        await prefs.setString("dbase", _dbase!);
        await prefs.setString("nama", sales!);
        await prefs.setString("cabang", cabang!);
        await prefs.setString("jabatan", jabatan!);
        await prefs.setString("sls_kode", sls_kode!);
        await prefs.setString("kar_nik", kar_nik!);
        await prefs.setString("versi", _appVersi!);

        if ((jabatan == 'Sales Marketing') || (jabatan == "Marketing")) {
          await prefs.setInt("status", 0);
        } else if ((jabatan == 'Direktur') || (jabatan == 'NSM') || (jabatan == 'Supervisor')) {
          await prefs.setInt("status", 99);
        } else {
          await prefs.setInt("status", 1);
        }

        await sendLogToServer(
            "LOGIN_SAVE",
            "email=${_emailController.text}, nama=$sales, cabang=$cabang, jabatan=$jabatan, sls_kode=$sls_kode, nik=$kar_nik, versi=$_appVersi"
        );

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Berhasil Registrasi',
            style: TextStyle(color: Colors.white),
          ),
        ));

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Aktivasi()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          duration: Duration(seconds: 5),
          content: Text("Email sudah pernah terdaftar di device lain!"),
          backgroundColor: Colors.red,
        ));
        await sendLogToServer("LOGIN_FAIL", "status=${response.statusCode}, body=${response.body}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 5),
        content: Text("Error: $e"),
        backgroundColor: Colors.red,
      ));
      await sendLogToServer("LOGIN_ERROR", e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> sendLogToServer(String event, String detail) async {
    final prefs = await SharedPreferences.getInstance();
    final logData = {
      "nama": prefs.getString('nama') ?? 'UNKNOWN',
      "cabang": prefs.getString('cabang') ?? 'UNKNOWN',
      "event": event,
      "detail": detail,
    };

    try {
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/log"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(logData),
      );
    } catch (e) {
    }
  }

  @override
  void initState() {
    _inisialisasi();
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Column(
                    children: [
                      Text(
                        "GOKU",
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

                Text(
                  "Registrasi Akun",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Silakan lengkapi data di bawah ini",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                _buildFormField(
                  "Email",
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            hintText: "Masukkan email Anda",
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Email harus diisi';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      _isLoading
                          ? const SizedBox(
                        width: 50,
                        height: 50,
                        child: CircularProgressIndicator(),
                      )
                          : ElevatedButton(
                        onPressed: _checkEmail,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Check',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _buildFormField(
                  "Cabang",
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: "Data akan terisi otomatis",
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    controller: TextEditingController(text: _cabang),
                  ),
                ),

                const SizedBox(height: 20),

                _buildFormField(
                  "Jabatan",
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: "Data akan terisi otomatis",
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    controller: TextEditingController(text: _jabatan),
                  ),
                ),

                const SizedBox(height: 20),

                _buildFormField(
                  "Salesman",
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: "Data akan terisi otomatis",
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    controller: TextEditingController(text: _sales),
                  ),
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                    onPressed: _validasiInput,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Registrasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                Center(
                  child: Column(
                    children: [
                      Image.asset(
                        "assets/bsm.png",
                        width: 91,
                        height: 45,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "PT Bumi Sarana Maju",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Versi $_appVersi",
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}