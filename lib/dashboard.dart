import 'package:flutter/material.dart';
import 'package:goku/capaian_marketing.dart';
import 'package:goku/capaian_sales.dart';
import 'package:goku/capaian_sales_pimpinan.dart';
import 'package:goku/cek_stock.dart';
import 'package:goku/history_jual.dart';
import 'package:goku/history_jual_pimpinan.dart';
import 'package:goku/list_produk_nsm.dart';
import 'package:goku/listpf.dart';
import 'package:goku/models/capaian_sales_models.dart';
import 'package:goku/piutang.dart';
import 'package:goku/piutang_pimpinan.dart';
import 'package:goku/produk_fokus.dart';
import 'package:goku/rekap_visit.dart';
import 'package:goku/rekap_visit_mgr.dart';
import 'package:goku/rencana_kunjungan.dart';
import 'package:goku/sales_order.dart';
import 'package:goku/setoran.dart';
import 'package:goku/visit.dart';
import 'package:goku/login.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:deep_pick/deep_pick.dart';
import 'config/app_config.dart';
import 'history_harga.dart';
import 'dart:async';
import 'estimasi_sales.dart';
import 'estimasi_inkaso.dart';
import 'realisasi_estimasi_sls.dart';
import 'project_list.dart';
import 'laporan_project.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:goku/models/project_capaian_model.dart';
import 'dart:math';
import 'package:intl/intl.dart';


class Dashboard extends StatefulWidget {
  final bool isOfflineMode;

  const Dashboard({super.key, this.isOfflineMode = false});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String? _kar_nama = "Nama Salesman";
  String? _kar_cabang = "Nama Cabang";
  String? _kar_jabatan = "Jabatan";
  String? _kar_nik;
  String? _sls_kode;
  String? _dbase;
  int? _status;
  bool _isOfflineMode = false;
  bool _isOnline = true;
  Timer? _connectionTimer;

  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  bool _isRefreshing = false;

  final List<int> _months = List.generate(12, (i) => i + 1);
  final List<int> _years = List.generate(10, (i) => DateTime.now().year - 5 + i);


  @override
  void initState() {
    _isOfflineMode = widget.isOfflineMode;

    _loadInitialData();
    _checkConnectionAndLoadData();
    _startConnectionListener();
    // _ambilData();
    super.initState();
  }

  @override
  void dispose() {
    _connectionTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      print("=== INITIAL SHARED PREFERENCES DATA ===");
      print("nama: ${prefs.getString('nama')}");
      print("cabang: ${prefs.getString('cabang')}");
      print("jabatan: ${prefs.getString('jabatan')}");
      print("dbase: ${prefs.getString('dbase')}");
      print("status: ${prefs.getInt('status')}");

      setState(() {
        _kar_nama = prefs.getString('nama') ?? 'Nama Salesman';
        _kar_cabang = prefs.getString('cabang') ?? 'Nama Cabang';
        _kar_jabatan = prefs.getString('jabatan') ?? 'Jabatan';
        _kar_nik = prefs.getString('kar_nik');
        _sls_kode = prefs.getString('sls_kode');
        _dbase = prefs.getString('dbase');
        _status = prefs.getInt('status') ?? 0;
      });

      print("=== AFTER SETSTATE ===");
      print("_kar_nama: $_kar_nama");
      print("_kar_cabang: $_kar_cabang");
      print("_kar_jabatan: $_kar_jabatan");

    } catch (e) {
      print("❌ ERROR IN _loadInitialData: $e");
    }
  }

  Future<void> _checkConnectionAndLoadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Jika dari launcher sudah offline, atau cek ulang
    bool isOnline = await _checkInternetConnection();

    setState(() {
      _isOnline = isOnline;
      _isOfflineMode = !isOnline || widget.isOfflineMode;
    });

    print("=== CONNECTION CHECK ===");
    print("isOnline: $isOnline");
    print("widget.isOfflineMode: ${widget.isOfflineMode}");
    print("_isOfflineMode: $_isOfflineMode");

    if (_isOfflineMode) {
      print("DASHBOARD OFFLINE: Loading cached data");
      _loadCachedData(prefs);
      _showOfflineSnackbar();
    } else {
      print("DASHBOARD ONLINE: Loading fresh data");
      _ambilData();
    }
  }

  void _startConnectionListener() {
    _connectionTimer = Timer.periodic(Duration(seconds: 10), (timer) async {
      bool isOnline = await _checkInternetConnection();
      if (mounted) {
        setState(() {
          if (_isOnline != isOnline) {
            _isOnline = isOnline;
            if (isOnline) {
              _onConnectionRestored();
            } else {
              _onConnectionLost();
            }
          }
        });
      }
    });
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

  void _loadCachedData(SharedPreferences prefs) {
    print("=== LOADING CACHED DATA ===");
    print("Before - nama: ${prefs.getString('nama')}");
    print("Before - cabang: ${prefs.getString('cabang')}");
    print("Before - jabatan: ${prefs.getString('jabatan')}");

    // Safe data loading dengan default values
    setState(() {
      _kar_nama = prefs.getString('nama') ?? 'Nama Salesman';
      _kar_cabang = prefs.getString('cabang') ?? 'Nama Cabang';
      _kar_jabatan = prefs.getString('jabatan') ?? 'Jabatan';
      _kar_nik = prefs.getString('kar_nik');
      _sls_kode = prefs.getString('sls_kode');
      _dbase = prefs.getString('dbase');
      _status = prefs.getInt('status') ?? 0;
    });

    print("After - _kar_nama: $_kar_nama");
    print("After - _kar_cabang: $_kar_cabang");
    print("After - _kar_jabatan: $_kar_jabatan");
  }

  void _onConnectionRestored() {
    print("CONNECTION RESTORED: Refreshing data");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Row(
          children: [
            Icon(Icons.wifi, color: Colors.white),
            SizedBox(width: 8),
            Text('Koneksi internet pulih', style: TextStyle(color: Colors.white)),
          ],
        ),
        duration: Duration(seconds: 3),
      ),
    );

    // Refresh data
    _ambilData();

    // Update offline status
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('offline_mode', false);
    });

    setState(() {
      _isOfflineMode = false;
    });
  }

  void _onConnectionLost() {
    print("CONNECTION LOST: Switching to offline mode");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.orange,
        content: Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.white),
            SizedBox(width: 8),
            Text('Mode offline - Koneksi terbatas', style: TextStyle(color: Colors.white)),
          ],
        ),
        duration: Duration(seconds: 5),
      ),
    );

    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('offline_mode', true);
    });

    setState(() {
      _isOfflineMode = true;
    });
  }

  void _showOfflineSnackbar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mode offline - Beberapa fitur mungkin tidak tersedia',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          duration: Duration(seconds: 5),
        ),
      );
    });
  }

  Future<void> _refreshAllData() async {
    if (!_isOnline) return;

    setState(() {
      _isRefreshing = true;
    });

    // Trigger refresh di kedua card
    setState(() {});

    // Tunggu sebentar untuk refresh
    await Future.delayed(Duration(milliseconds: 500));

    setState(() {
      _isRefreshing = false;
    });
  }

  String getMonthName(int month) {
    switch (month) {
      case 1: return 'Januari';
      case 2: return 'Februari';
      case 3: return 'Maret';
      case 4: return 'April';
      case 5: return 'Mei';
      case 6: return 'Juni';
      case 7: return 'Juli';
      case 8: return 'Agustus';
      case 9: return 'September';
      case 10: return 'Oktober';
      case 11: return 'November';
      case 12: return 'Desember';
      default: return '';
    }
  }

  Widget _buildFilterRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedMonth,
                  isExpanded: true,
                  icon: Icon(Icons.arrow_drop_down, size: 20, color: Colors.grey[600]),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[800],
                    fontWeight: FontWeight.w500,
                  ),
                  items: _months.map((month) {
                    return DropdownMenuItem(
                      value: month,
                      child: Text(getMonthName(month)),
                    );
                  }).toList(),
                  onChanged: _isOnline ? (value) {
                    setState(() {
                      _selectedMonth = value!;
                    });
                    _refreshAllData();
                  } : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedYear,
                  isExpanded: true,
                  icon: Icon(Icons.arrow_drop_down, size: 20, color: Colors.grey[600]),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[800],
                    fontWeight: FontWeight.w500,
                  ),
                  items: _years.map((year) {
                    return DropdownMenuItem(
                      value: year,
                      child: Text(year.toString()),
                    );
                  }).toList(),
                  onChanged: _isOnline ? (value) {
                    setState(() {
                      _selectedYear = value!;
                    });
                    _refreshAllData();
                  } : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[600]!, Colors.blue[500]!],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _isOnline ? _refreshAllData : null,
                child: Center(
                  child: _isRefreshing
                      ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Icon(Icons.refresh, size: 20, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _ambilData() async {
    if (!_isOnline) {
      print("DATA LOAD: Offline, using cached data");
      _loadCachedData(await SharedPreferences.getInstance());
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? dbase = prefs.getString("dbase");
      final String? kar_nama = prefs.getString('nama');
      final String? kar_cabang = prefs.getString("cabang");
      final String? kar_jabatan = prefs.getString("jabatan");
      final String? kar_nik = prefs.getString("kar_nik");
      final String? sls_kode = prefs.getString("sls_kode");
      final int? status = prefs.getInt("status");

      print("====TESS");
      print(kar_jabatan);

      // Validasi data critical
      if (dbase == null || dbase.isEmpty) {
        throw Exception("Invalid database configuration");
      }

      // Update group WA data
      try {
        final response = await http.post(
          Uri.parse("${AppConfig.baseUrl}/groupwa"),
          headers: {"Content-Type": "application/x-www-form-urlencoded"},
          body: {"cabang": kar_cabang},
        ).timeout(Duration(seconds: 10));

        if (response.statusCode == 200) {
          final datagroupwa = jsonDecode(response.body);
          final id_group = pick(datagroupwa, 'data', 0, 'group_id').asStringOrNull();
          if (id_group != null) {
            await prefs.setString("groupwa", id_group);
          }
        }
      } catch (e) {
        print("Group WA update failed: $e");
        // Continue without group WA update
      }

      setState(() {
        _dbase = dbase;
        _kar_nama = kar_nama;
        _kar_cabang = kar_cabang;
        _kar_jabatan = kar_jabatan;
        _kar_nik = kar_nik;
        _sls_kode = sls_kode;
        _status = status;
      });

      // Update last sync timestamp
      await prefs.setString('last_sync', DateTime.now().toIso8601String());
      await prefs.setBool('offline_mode', false);

    } catch (e) {
      print("DATA LOAD ERROR: $e - Falling back to cached data");
      // Fallback ke cached data
      _loadCachedData(await SharedPreferences.getInstance());
      setState(() {
        _isOfflineMode = true;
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
      //"timestamp": DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/log"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(logData),
      );
      print("✅ Log terkirim: ${response.body}");
    } catch (e) {
      print("❌ Gagal kirim log: $e");
    }
  }

  Future<ProjectCapaian> _fetchProjectCapaian(int bulan, int tahun) async {
    if (!_isOnline) {
      return ProjectCapaian(salesman: _kar_nama ?? '', target: 0, total: 0, persentase: 0);
    }

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/capaian_project'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": _dbase ?? '',
          "periode": bulan.toString(),
          "tahun": tahun.toString(),
          "sls_kode": _sls_kode ?? '',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          return ProjectCapaian.fromJson(result['data']);
        }
      }
      return ProjectCapaian(salesman: _kar_nama ?? '', target: 0, total: 0, persentase: 0);
    } catch (e) {
      print("Error fetch project capaian: $e");
      return ProjectCapaian(salesman: _kar_nama ?? '', target: 0, total: 0, persentase: 0);
    }
  }

  Future<void> _showLogoutDialog() async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Konfirmasi Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text('Apakah Anda yakin ingin logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _logout();
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showGantiDeviceDialog() async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Ganti Device',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Anda akan logout dari device ini dan dapat login kembali di device lain. Apakah Anda yakin?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _gantiDevice();
              },
              child: const Text(
                'Ganti Device',
                style: TextStyle(color: Colors.orange),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? email = prefs.getString('email');

      if (email != null && email.isNotEmpty) {
        final response = await http.post(
          Uri.parse("${AppConfig.baseUrl}/karyawan/logout"),
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          body: {
            "email": email
          },
        );

        if (response.statusCode == 200) {
          print("Logout berhasil di server");
        } else {
          print("Gagal update status logout di server");
        }
      }

      // Hapus data lokal
      await prefs.clear();

      // Navigate ke login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const Login()),
      );

    } catch (e) {
      print("Error during logout: $e");
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const Login()),
      );
    }
  }

  Future<void> _gantiDevice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? email = prefs.getString('email');

      if (email != null && email.isNotEmpty) {
        // Panggil API untuk reset device ID atau update status device
        final response = await http.post(
          Uri.parse("${AppConfig.baseUrl}/karyawan/ganti-device"),
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          body: {
            "email": email,
            "action": "ganti_device"
          },
        );

        if (response.statusCode == 200) {
          print("Ganti device berhasil di server");
        } else {
          print("Gagal update status ganti device di server");
        }
      }

      // Hapus data lokal (sama seperti logout)
      await prefs.clear();

      // Tampilkan pesan konfirmasi sebelum ke login
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            'Device berhasil direset. Silakan login di device baru.',
            style: TextStyle(color: Colors.white),
          ),
          duration: Duration(seconds: 3),
        ),
      );

      // Navigate ke login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const Login()),
      );

    } catch (e) {
      print("Error during ganti device: $e");

      // Tetap lanjut ke logout meski ada error
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const Login()),
      );
    }
  }

  Future<bool> showExitPopup() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Aplikasi'),
        content: const Text('Anda yakin ingin keluar dari Aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Iya'),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: showExitPopup,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            _kar_nama! + ' - ' + _kar_cabang!,
            style: TextStyle(
              color: Colors.grey[800],
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.logout, color: Colors.grey[600]),
              onPressed: showExitPopup,
            ),
          ],
        ),
        body: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildFilterRow(),
          const SizedBox(height: 12),
          CapaianCard(
            dbase: _dbase,
            slsKode: _sls_kode,
            salesmanName: _kar_nama,
            isOnline: _isOnline,
            month: _selectedMonth,
            year: _selectedYear,
            refreshKey: _isRefreshing,
          ),
          const SizedBox(height: 16),
          _buildMenuGrid(),
          const SizedBox(height: 24),
          _buildVersionInfo(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[800],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_kar_nama!, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(_kar_jabatan!, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(_kar_cabang!, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                  ],
                ),
              ),
              if (_isOfflineMode)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.wifi_off, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text('OFFLINE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
            ],
          ),
          if (_isOfflineMode)
            Container(
              margin: EdgeInsets.only(top: 8),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, size: 16, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Koneksi terbatas - Beberapa fitur tidak tersedia',
                      style: TextStyle(color: Colors.orange[800], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Widget _buildProjectCapaianCard() {
  //   return ProjectCapaianCard(
  //     dbase: _dbase,
  //     slsKode: _sls_kode,
  //     salesmanName: _kar_nama,
  //     isOnline: _isOnline,
  //   );
  // }

  Widget _buildMenuGrid() {
    List<MenuItems> menuItems = _getMenuItems();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        return _buildMenuCard(menuItems[index]);
      },
    );
  }

  List<MenuItems> _getMenuItems() {
    return [
      MenuItems(
        title: "Visit",
        icon: Icons.pin_drop_rounded,
        color: _isOfflineMode ? Colors.grey : Colors.red,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const Visit()));
        },
      ),
      MenuItems(
        title: "Rekap Visit",
        icon: Icons.content_paste_go,
        color: _isOfflineMode ? Colors.grey : Colors.orange,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          if (_status == 1 || _status == 99) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const RekapVisitMgr()));
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RekapVisit(dbase: _dbase, nama: _kar_nama)),
            );
          }
        },
      ),
      // MenuItems(
      //   title: "Setoran Tunai",
      //   icon: Icons.account_balance_wallet,
      //   color: Colors.green,
      //   onTap: () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => Setoran(
      //           dbase: _dbase,
      //           nama: _kar_nama,
      //         ),
      //       ),
      //     );
      //   },
      // ),
      // MenuItems(
      //   title: "Rencana Kunjungan",
      //   icon: Icons.schedule,
      //   color: Colors.blue,
      //   onTap: () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => RencanaKunjungan(
      //           dbase: _dbase,
      //           nama: _kar_nama,
      //           cabang: _kar_cabang,
      //         ),
      //       ),
      //     );
      //   },
      // ),
      MenuItems(
        title: "Sales Order",
        icon: Icons.shopping_bag_rounded,
        color: _isOfflineMode ? Colors.grey : Colors.brown,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SalesOrder(dbase: _dbase, nama: _kar_nama, sls_kode: _sls_kode)),
          );
        },
      ),
      MenuItems(
        title: "Cek Stock",
        icon: Icons.inventory_2,
        color: _isOfflineMode ? Colors.grey : Colors.blueGrey,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CekStock()),
          );
        },
      ),
      MenuItems(
        title: "Produk Fokus",
        icon: Icons.folder_copy,
        color: _isOfflineMode ? Colors.grey : Colors.deepOrange,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ProdukFokus()),
          );
        },
      ),
      MenuItems(
        title: "Daftar Penjualan PF",
        icon: Icons.attach_money,
        color: _isOfflineMode ? Colors.grey : Colors.green,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ListPF()),
          );
        },
      ),
      MenuItems(
        title: "Capaian Marketing",
        icon: Icons.auto_graph_outlined,
        color: _isOfflineMode ? Colors.grey : Colors.purple,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CapaianMarketing()),
          );
        },
      ),
      MenuItems(
        title: "Capaian Sales",
        icon: Icons.trending_up,
        color: _isOfflineMode ? Colors.grey : Colors.teal,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          if (_status == 99) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CapaianSalesPimpinan(dbase: _dbase),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CapaianSales(dbase: _dbase),
              ),
            );
          }
        },
      ),
      MenuItems(
        title: "Data Piutang",
        icon: Icons.credit_card,
        color: _isOfflineMode ? Colors.grey : Colors.indigo,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          if (_status == 99) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PiutangPimpinan()),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Piutang(dbase: _dbase),
              ),
            );
          }
        },
      ),
      MenuItems(
        title: "History Jual",
        icon: Icons.history,
        color: _isOfflineMode ? Colors.grey : Colors.cyan,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          if (_status == 99) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HistoryJualPimpinan()),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HistoryJual(dbase: _dbase),
              ),
            );
          }
        },
      ),
      MenuItems(
        title: "History Harga",
        icon: Icons.library_books,
        color: _isOfflineMode ? Colors.grey : Colors.deepPurpleAccent,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HistoryHarga(dbase: _dbase),
              ),
            );
        },
      ),
      MenuItems(
        title: "Estimasi Sales",
        icon: Icons.analytics,
        color: _isOfflineMode ? Colors.grey : Colors.pink,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EstimasiSales(
                dbase: _dbase,
                nama: _kar_nama,
                sls_kode: _sls_kode,// Ambil dari API atau config
              ),
            ),
          );
        },
      ),
      MenuItems(
        title: "Inkaso",
        icon: Icons.credit_card,
        color: _isOfflineMode ? Colors.grey : Colors.purple,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EstimasiInkaso(
                dbase: _dbase,
                nama: _kar_nama,
                sls_kode: _sls_kode,
              ),
            ),
          );
        },
      ),
      MenuItems(
        title: "Laporan Estimasi",
        icon: Icons.summarize,
        color: _isOfflineMode ? Colors.grey : Colors.purple,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LaporanEstimasiSales()),
          );
        },
      ),
      MenuItems(
        title: "Project",
        icon: Icons.assignment,
        color: _isOfflineMode ? Colors.grey : Colors.deepPurple,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ProjectList()),
          );
        },
      ),
      MenuItems(
        title: "Laporan Project",
        icon: Icons.assignment,
        color: _isOfflineMode ? Colors.grey : Colors.deepPurple,
        onTap: _isOfflineMode ? _showOfflineMessage : () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LaporanProject()),
          );
        },
      ),
      MenuItems(
        title: "Ganti Device",
        icon: Icons.phone_android,
        color: _isOfflineMode ? Colors.grey : Colors.orange,
        onTap: _isOfflineMode ? _showOfflineMessage : _showGantiDeviceDialog,
      ),
      if (_status == 99)
        MenuItems(
          title: "List Produk",
          icon: Icons.list_alt,
          color: _isOfflineMode ? Colors.grey : Colors.blue,
          onTap: _isOfflineMode ? _showOfflineMessage : () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ListProdukNSM()),
            );
          },
        ),
    ];
  }

  void _showOfflineMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.orange,
        content: Text('Fitur tidak tersedia dalam mode offline'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildMenuCard(MenuItems item) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: item.onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVersionInfo() {
    return Center(
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 16),
          Text(
            "Versi 2.4.1+1",
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class MenuItems {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  MenuItems({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class ProjectCapaianCard extends StatefulWidget {
  final String? dbase;
  final String? slsKode;
  final String? salesmanName;
  final bool isOnline;
  final int month;
  final int year;
  final bool refreshKey;

  const ProjectCapaianCard({
    super.key,
    this.dbase,
    this.slsKode,
    this.salesmanName,
    required this.isOnline,
    required this.month,
    required this.year,
    required this.refreshKey,
  });

  @override
  State<ProjectCapaianCard> createState() => _ProjectCapaianCardState();
}

class _ProjectCapaianCardState extends State<ProjectCapaianCard> with SingleTickerProviderStateMixin {
  ProjectCapaian? _data;
  bool _isLoading = false;
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _data = ProjectCapaian(salesman: widget.salesmanName ?? '', target: 0, total: 0, persentase: 0);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    if (widget.isOnline) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchData();
      });
    }
  }

  @override
  void didUpdateWidget(ProjectCapaianCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month ||
        oldWidget.year != widget.year ||
        oldWidget.refreshKey != widget.refreshKey) {
      if (widget.isOnline) {
        _fetchData();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    if (!widget.isOnline) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/capaian_project'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": widget.dbase ?? '',
          "periode": widget.month.toString(),
          "tahun": widget.year.toString(),
          "sls_kode": widget.slsKode ?? '',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _data = ProjectCapaian.fromJson(result['data']);
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleExpand() {
    if (_isExpanded) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  String formatAmount(double value) {
    String priceInText = "";
    String price = value.toInt().toString();
    int counter = 0;
    for (int i = (price.length - 1); i >= 0; i--) {
      counter++;
      String str = price[i];
      if ((counter % 3) != 0 && i != 0) {
        priceInText = "$str$priceInText";
      } else if (i == 0) {
        priceInText = "$str$priceInText";
      } else {
        priceInText = ",$str$priceInText";
      }
    }
    return priceInText.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.assessment, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Capaian Sales',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Target Sales',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${formatAmount(_data?.target ?? 0)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[200],
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Capaian Sales',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${formatAmount(_data?.total ?? 0)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[200],
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'PERSENTASE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(_data?.persentase ?? 0).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: (_data?.persentase ?? 0) >= 100 ? Colors.green[700] : Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _toggleExpand,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpanded ? 'Tutup Grafik' : 'Lihat Grafik',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blue[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizeTransition(
            sizeFactor: _animation,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: SfCartesianChart(
                      primaryXAxis: CategoryAxis(
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                        majorGridLines: const MajorGridLines(width: 0),
                      ),
                      primaryYAxis: NumericAxis(
                        labelFormat: '{value}',
                        title: AxisTitle(
                          text: 'Juta (Rp)',
                          textStyle: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                        majorGridLines: MajorGridLines(
                          color: Colors.grey[200],
                          width: 0.5,
                        ),
                      ),
                      tooltipBehavior: TooltipBehavior(enable: true),
                      series: <ColumnSeries<ChartData, String>>[
                        ColumnSeries<ChartData, String>(
                          dataSource: <ChartData>[
                            ChartData('Target', _data?.target ?? 0),
                            ChartData('Capaian', _data?.total ?? 0),
                          ],
                          xValueMapper: (ChartData data, _) => data.category,
                          yValueMapper: (ChartData data, _) => data.value,
                          name: 'Nilai',
                          pointColorMapper: (ChartData data, _) {
                            return data.category == 'Target'
                                ? Colors.blue[400]!
                                : (_data?.total ?? 0) >= (_data?.target ?? 0)
                                ? Colors.green[400]!
                                : Colors.orange[400]!;
                          },
                          dataLabelSettings: const DataLabelSettings(
                            isVisible: true,
                            labelPosition: ChartDataLabelPosition.outside,
                            textStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                          enableTooltip: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChartData {
  final String category;
  final double value;

  ChartData(this.category, this.value);
}

class PiutangCapaianCard extends StatefulWidget {
  final String? dbase;
  final String? slsKode;
  final String? salesmanName;
  final bool isOnline;
  final int month;
  final int year;
  final bool refreshKey;

  const PiutangCapaianCard({
    super.key,
    this.dbase,
    this.slsKode,
    this.salesmanName,
    required this.isOnline,
    required this.month,
    required this.year,
    required this.refreshKey,
  });

  @override
  State<PiutangCapaianCard> createState() => _PiutangCapaianCardState();
}

class _PiutangCapaianCardState extends State<PiutangCapaianCard> with SingleTickerProviderStateMixin {
  ProjectCapaian? _data;
  bool _isLoading = false;
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _data = ProjectCapaian(salesman: widget.salesmanName ?? '', target: 0, total: 0, persentase: 0);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    if (widget.isOnline) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchData();
      });
    }
  }

  @override
  void didUpdateWidget(PiutangCapaianCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month ||
        oldWidget.year != widget.year ||
        oldWidget.refreshKey != widget.refreshKey) {
      if (widget.isOnline) {
        _fetchData();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    if (!widget.isOnline) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/capaian_piutang'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": widget.dbase ?? '',
          "periode": widget.month.toString(),
          "tahun": widget.year.toString(),
          "sls_kode": widget.slsKode ?? '',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _data = ProjectCapaian.fromJson(result['data']);
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetch piutang capaian: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleExpand() {
    if (_isExpanded) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  String formatAmount(double value) {
    String priceInText = "";
    String price = value.toInt().toString();
    int counter = 0;
    for (int i = (price.length - 1); i >= 0; i--) {
      counter++;
      String str = price[i];
      if ((counter % 3) != 0 && i != 0) {
        priceInText = "$str$priceInText";
      } else if (i == 0) {
        priceInText = "$str$priceInText";
      } else {
        priceInText = ",$str$priceInText";
      }
    }
    return priceInText.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.credit_card, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Capaian Piutang',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Target Piutang',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${formatAmount(_data?.target ?? 0)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[200],
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Capaian Piutang',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${formatAmount(_data?.total ?? 0)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[200],
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'PERSENTASE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(_data?.persentase ?? 0).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: (_data?.persentase ?? 0) >= 100 ? Colors.green[700] : Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _toggleExpand,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpanded ? 'Tutup Grafik' : 'Lihat Grafik',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blue[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizeTransition(
            sizeFactor: _animation,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: SfCartesianChart(
                      primaryXAxis: CategoryAxis(
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                        majorGridLines: const MajorGridLines(width: 0),
                      ),
                      primaryYAxis: NumericAxis(
                        labelFormat: '{value}',
                        title: AxisTitle(
                          text: 'Juta (Rp)',
                          textStyle: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                        majorGridLines: MajorGridLines(
                          color: Colors.grey[200],
                          width: 0.5,
                        ),
                      ),
                      tooltipBehavior: TooltipBehavior(enable: true),
                      series: <ColumnSeries<ChartData, String>>[
                        ColumnSeries<ChartData, String>(
                          dataSource: <ChartData>[
                            ChartData('Target', _data?.target ?? 0),
                            ChartData('Capaian', _data?.total ?? 0),
                          ],
                          xValueMapper: (ChartData data, _) => data.category,
                          yValueMapper: (ChartData data, _) => data.value,
                          name: 'Nilai',
                          pointColorMapper: (ChartData data, _) {
                            return data.category == 'Target'
                                ? Colors.blue[400]!
                                : (_data?.total ?? 0) >= (_data?.target ?? 0)
                                ? Colors.green[400]!
                                : Colors.orange[400]!;
                          },
                          dataLabelSettings: const DataLabelSettings(
                            isVisible: true,
                            labelPosition: ChartDataLabelPosition.outside,
                            textStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                          enableTooltip: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CapaianCard extends StatefulWidget {
  final String? dbase;
  final String? slsKode;
  final String? salesmanName;
  final bool isOnline;
  final int month;
  final int year;
  final bool refreshKey;

  const CapaianCard({
    super.key,
    this.dbase,
    this.slsKode,
    this.salesmanName,
    required this.isOnline,
    required this.month,
    required this.year,
    required this.refreshKey,
  });

  @override
  State<CapaianCard> createState() => _CapaianCardState();
}

class _CapaianCardState extends State<CapaianCard> with TickerProviderStateMixin {
  late final PageController _pageController;
  int _currentPage = 0;

  ProjectCapaian? _dataSales;
  ProjectCapaian? _dataPiutang;
  bool _isLoadingSales = false;
  bool _isLoadingPiutang = false;
  bool _isExpandedSales = false;
  bool _isExpandedPiutang = false;
  late AnimationController _animationControllerSales;
  late AnimationController _animationControllerPiutang;
  late Animation<double> _animationSales;
  late Animation<double> _animationPiutang;

  final numberFormat = NumberFormat("#,###", "id_ID");
  final _numberFormat = NumberFormat("#,###", "id_ID");

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _dataSales = ProjectCapaian(salesman: widget.salesmanName ?? '', target: 0, total: 0, persentase: 0);
    _dataPiutang = ProjectCapaian(salesman: widget.salesmanName ?? '', target: 0, total: 0, persentase: 0);

    _animationControllerSales = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationSales = CurvedAnimation(
      parent: _animationControllerSales,
      curve: Curves.easeInOut,
    );

    _animationControllerPiutang = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationPiutang = CurvedAnimation(
      parent: _animationControllerPiutang,
      curve: Curves.easeInOut,
    );

    if (widget.isOnline) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchAllData();
      });
    }
  }

  @override
  void didUpdateWidget(CapaianCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month ||
        oldWidget.year != widget.year ||
        oldWidget.refreshKey != widget.refreshKey) {
      if (widget.isOnline) {
        _fetchAllData();
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationControllerSales.dispose();
    _animationControllerPiutang.dispose();
    super.dispose();
  }

  Future<void> _fetchAllData() async {
    await Future.wait([
      _fetchSalesData(),
      _fetchPiutangData(),
    ]);
  }

  Future<void> _fetchSalesData() async {
    if (!widget.isOnline) return;

    setState(() => _isLoadingSales = true);

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/capaian_project'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": widget.dbase ?? '',
          "periode": widget.month.toString(),
          "tahun": widget.year.toString(),
          "sls_kode": widget.slsKode ?? '',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _dataSales = ProjectCapaian.fromJson(result['data']);
          });
        }
      }
    } catch (e) {
      print("Error fetch sales: $e");
    } finally {
      setState(() => _isLoadingSales = false);
    }
  }

  Future<void> _fetchPiutangData() async {
    if (!widget.isOnline) return;

    setState(() => _isLoadingPiutang = true);

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/capaian_piutang'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": widget.dbase ?? '',
          "periode": widget.month.toString(),
          "tahun": widget.year.toString(),
          "sls_kode": widget.slsKode ?? '',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _dataPiutang = ProjectCapaian.fromJson(result['data']);
          });
        }
      }
    } catch (e) {
      print("Error fetch piutang: $e");
    } finally {
      setState(() => _isLoadingPiutang = false);
    }
  }

  void _toggleExpandSales() {
    if (_isExpandedSales) {
      _animationControllerSales.reverse();
    } else {
      _animationControllerSales.forward();
    }
    setState(() {
      _isExpandedSales = !_isExpandedSales;
    });
  }

  void _toggleExpandPiutang() {
    if (_isExpandedPiutang) {
      _animationControllerPiutang.reverse();
    } else {
      _animationControllerPiutang.forward();
    }
    setState(() {
      _isExpandedPiutang = !_isExpandedPiutang;
    });
  }

  String formatAmount(double value) {
    if (value == 0) return "0";
    String price = value.toInt().toString();
    String result = "";
    int count = 0;
    for (int i = price.length - 1; i >= 0; i--) {
      count++;
      result = price[i] + result;
      if (count % 3 == 0 && i != 0) {
        result = ".$result";
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tab Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _buildTabButton(0, 'Capaian Sales', Icons.trending_up),
                const SizedBox(width: 8),
                _buildTabButton(1, 'Capaian Piutang', Icons.credit_card),
              ],
            ),
          ),

          // Content
          _buildContent(),

          // Dot Indicator
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _currentPage == index ? 16 : 6,
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: _currentPage == index
                      ? Colors.blue[600]
                      : Colors.grey[300],
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SizedBox(
      height: _isExpandedSales || _isExpandedPiutang ? 280 : 120,
      child: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
        },
        children: [
          _buildSalesContent(),
          _buildPiutangContent(),
        ],
      ),
    );
  }

  Widget _buildSalesContent() {
    final data = _dataSales;
    final isLoading = _isLoadingSales;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            Column(
              children: [
                // Value Cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Target Sales',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${formatAmount(data?.target ?? 0)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Capaian Sales',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.green[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${formatAmount(data?.total ?? 0)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (data?.persentase ?? 0) >= 100 ? Colors.green[50] : Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Persentase',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: (data?.persentase ?? 0) >= 100 ? Colors.green[700] : Colors.orange[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(data?.persentase ?? 0).toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: (data?.persentase ?? 0) >= 100 ? Colors.green[800] : Colors.orange[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Progress Bar
                Container(
                  width: double.infinity,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: ((data?.persentase ?? 0) / 100).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (data?.persentase ?? 0) >= 100 ? Colors.green : Colors.orange,
                            (data?.persentase ?? 0) >= 100 ? Colors.green[400]! : Colors.orange[400]!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Expand Button
                GestureDetector(
                  onTap: _toggleExpandSales,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpandedSales ? 'Tutup Grafik' : 'Lihat Grafik',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blue[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _isExpandedSales ? 0.5 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Chart
                if (_isExpandedSales)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SizedBox(
                      height: 140,
                      child: SfCartesianChart(
                        plotAreaBorderWidth: 0,
                        margin: const EdgeInsets.all(0),
                        primaryXAxis: CategoryAxis(
                          labelStyle: const TextStyle(fontSize: 11),
                          majorGridLines: const MajorGridLines(width: 0),
                        ),
                        primaryYAxis: NumericAxis(
                          labelFormat: '{value}',
                          title: AxisTitle(text: 'Juta (Rp)', textStyle: TextStyle(fontSize: 10)),
                          majorGridLines: MajorGridLines(color: Colors.grey[200], width: 0.5),
                          minimum: 0,
                          numberFormat: _numberFormat,
                        ),
                        series: <ColumnSeries<ChartData, String>>[
                          ColumnSeries<ChartData, String>(
                            dataSource: [
                              ChartData('Target', data?.target ?? 0),
                              ChartData('Capaian', data?.total ?? 0),
                            ],
                            xValueMapper: (d, _) => d.category,
                            yValueMapper: (d, _) => d.value,
                            pointColorMapper: (d, _) {
                              return d.category == 'Target'
                                  ? Colors.blue[400]!
                                  : (data?.total ?? 0) >= (data?.target ?? 0)
                                  ? Colors.green[400]!
                                  : Colors.orange[400]!;
                            },
                            dataLabelSettings: DataLabelSettings(
                              isVisible: true,
                              labelPosition: ChartDataLabelPosition.outside,
                              textStyle: const TextStyle(fontSize: 10),
                              // format: NumberFormat.compact(), // Format data label juga
                              // numberFormat: NumberFormat("#,###"),
                            ),
                            enableTooltip: true,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPiutangContent() {
    final data = _dataPiutang;
    final isLoading = _isLoadingPiutang;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Target Piutang',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.teal[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${formatAmount(data?.target ?? 0)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Capaian Piutang',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.green[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${formatAmount(data?.total ?? 0)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (data?.persentase ?? 0) >= 100 ? Colors.green[50] : Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Persentase',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: (data?.persentase ?? 0) >= 100 ? Colors.green[700] : Colors.orange[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(data?.persentase ?? 0).toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: (data?.persentase ?? 0) >= 100 ? Colors.green[800] : Colors.orange[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: ((data?.persentase ?? 0) / 100).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (data?.persentase ?? 0) >= 100 ? Colors.green : Colors.orange,
                            (data?.persentase ?? 0) >= 100 ? Colors.green[400]! : Colors.orange[400]!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _toggleExpandPiutang,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpandedPiutang ? 'Tutup Grafik' : 'Lihat Grafik',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.teal[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _isExpandedPiutang ? 0.5 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: Colors.teal[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isExpandedPiutang)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SizedBox(
                      height: 140,
                      child: SfCartesianChart(
                        plotAreaBorderWidth: 0,
                        margin: const EdgeInsets.all(0),
                        primaryXAxis: CategoryAxis(
                          labelStyle: const TextStyle(fontSize: 11),
                          majorGridLines: const MajorGridLines(width: 0),
                        ),
                        primaryYAxis: NumericAxis(
                          labelFormat: '{value}',
                          title: AxisTitle(text: 'Juta (Rp)', textStyle: TextStyle(fontSize: 10)),
                          majorGridLines: MajorGridLines(color: Colors.grey[200], width: 0.5),
                          minimum: 0,
                          numberFormat: _numberFormat
                        ),
                        series: <ColumnSeries<ChartData, String>>[
                          ColumnSeries<ChartData, String>(
                            dataSource: [
                              ChartData('Target', data?.target ?? 0),
                              ChartData('Capaian', data?.total ?? 0),
                            ],
                            xValueMapper: (d, _) => d.category,
                            yValueMapper: (d, _) => d.value,
                            pointColorMapper: (d, _) {
                              return d.category == 'Target'
                                  ? Colors.teal[400]!
                                  : (data?.total ?? 0) >= (data?.target ?? 0)
                                  ? Colors.green[400]!
                                  : Colors.orange[400]!;
                            },
                            dataLabelSettings: const DataLabelSettings(
                              isVisible: true,
                              labelPosition: ChartDataLabelPosition.outside,
                              textStyle: TextStyle(fontSize: 10),
                            ),
                            enableTooltip: true,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String title, IconData icon) {
    final isSelected = _currentPage == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue[50] : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.blue[600] : Colors.grey[500],
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.blue[600] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}