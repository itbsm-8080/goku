import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'config/app_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class LaporanEstimasiSales extends StatefulWidget {
  const LaporanEstimasiSales({super.key});

  @override
  State<LaporanEstimasiSales> createState() => _LaporanEstimasiSalesState();
}

class _LaporanEstimasiSalesState extends State<LaporanEstimasiSales> {
  // Variables
  String _selectedPeriode = DateTime.now().month.toString();
  String _selectedTahun = DateTime.now().year.toString();
  bool _isLoading = false;
  String? _selectedCabang;
  String? _dbase;
  int? _status;
  String? _prefsDbase;
  String? _sls_kode;

  // Data untuk dropdown
  List _listCabang = [];
  List _listSalesman = [];
  String? _selectedSalesman;

  // Data laporan
  List<LaporanEstimasi> _listLaporan = [];
  List<LaporanEstimasi> _filteredLaporan = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  // Totals
  int _totalTarget = 0;
  int _totalEstimasi = 0;
  int _totalRealisasi = 0;

  // Design Colors
  final Color _primaryColor = Colors.blue[800]!;
  final Color _accentColor = Colors.blue[700]!;
  final Color _backgroundColor = Color(0xFFF8FAFD);
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF2D3748);
  final Color _textSecondary = Color(0xFF718096);

  @override
  void initState() {
    super.initState();
    _getUserData();
    _ambilCabang().then((_) {
      // Setelah cabang diambil, otomatis load salesman jika cabang sudah ada
      _loadSalesmanFromSelectedCabang();
    });
  }

  _loadSalesmanFromSelectedCabang() async {
    if (_status == 99 && _selectedCabang != null && _selectedCabang!.isNotEmpty) {
      // Cari dbase berdasarkan cabang yang sudah terpilih
      final selected = _listCabang.firstWhere(
            (cabang) => cabang['cabang'] == _selectedCabang,
        orElse: () => {},
      );

      if (selected.isNotEmpty) {
        setState(() {
          _dbase = selected['dbase'];
        });

        if (_dbase != null && _dbase!.isNotEmpty) {
          await _ambilSalesman(_dbase!);
        }
      }
    }
  }

  _getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _status = prefs.getInt("status");
      _prefsDbase = prefs.getString("dbase");
      _selectedCabang = prefs.getString("cabang");
      _sls_kode = prefs.getString("sls_kode");

      if (_status != 99) {
        _dbase = _prefsDbase;
        // Untuk non-status 99, set salesman dari data login
        _selectedSalesman = _sls_kode;
      }
    });
  }

  _ambilCabang() async {
    try {
      final response = await http.get(Uri.parse('${AppConfig.baseUrl}/cabang'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _listCabang = data['data'] ?? [];
        });
      }
    } catch (e) {
      print("Error loading cabang: $e");
    }
  }

  _ambilSalesman(String dbase) async {
    if (dbase.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/salesman"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"dbase": dbase},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _listSalesman = data['data'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error loading salesman: $e");
      setState(() => _isLoading = false);
    }
  }

  _loadLaporan() async {
    if ((_status == 99 && (_dbase == null || _dbase!.isEmpty)) ||
        (_status != 99 && (_prefsDbase == null || _prefsDbase!.isEmpty))) {
      _showSnackBar('Database tidak tersedia', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dbaseToUse = _status == 99 ? _dbase! : _prefsDbase!;
      final salesmanToUse = _status == 99 ? _selectedSalesman : _sls_kode;

      // Jika status 99 tapi salesman belum dipilih
      if (_status == 99 && (salesmanToUse == null || salesmanToUse.isEmpty)) {
        _showSnackBar('Pilih salesman terlebih dahulu', Colors.orange);
        setState(() => _isLoading = false);
        return;
      }

      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/estimasi-sales/laporan"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "dbase": dbaseToUse,
          "sls_kode": salesmanToUse,
          "periode": _selectedPeriode,
          "tahun": _selectedTahun,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final result = data['data'];
          setState(() {
            _listLaporan = (result['laporan'] as List)
                .map((item) => LaporanEstimasi.fromJson(item))
                .toList();
            _filteredLaporan = List.from(_listLaporan);
            _calculateTotals();
            _isLoading = false;
          });
        } else {
          throw Exception(data['message'] ?? 'Failed to load data');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      print("Error loading laporan: $e");
      _showSnackBar('Gagal memuat laporan: ${e.toString()}', Colors.red);
      setState(() => _isLoading = false);
    }
  }

  void _calculateTotals() {
    _totalTarget = _listLaporan.fold(0, (sum, item) => sum + item.targetSales);
    _totalEstimasi = _listLaporan.fold(0, (sum, item) => sum + item.estimasiSales);
    _totalRealisasi = _listLaporan.fold(0, (sum, item) => sum + item.realisasiSales);
  }

  void _filterLaporan(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _filteredLaporan = _listLaporan;
      } else {
        _filteredLaporan = _listLaporan.where((item) {
          final customerName = item.namaCustomer.toLowerCase();
          final customerCode = item.kodeCustomer.toLowerCase();
          final searchLower = query.toLowerCase();
          return customerName.contains(searchLower) || customerCode.contains(searchLower);
        }).toList();
      }
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          // Header
          _buildHeader(),

          // Filter Section
          _buildFilterSection(),

          // Search Bar (jika ada data)
          if (_listLaporan.isNotEmpty) _buildSearchBar(),

          // Data List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredLaporan.isEmpty
                ? _buildEmptyState()
                : _buildLaporanList(),
          ),

          // Bottom Summary (jika ada data)
          if (_listLaporan.isNotEmpty) _buildBottomSummary(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryColor, _accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.analytics_outlined, color: Colors.white, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Laporan Estimasi Sales",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                // BARIS 1: CABANG & SALESMAN (Status 99 only)
                if (_status == 99) ...[
                  Row(
                    children: [
                      Expanded(child: _buildCabangDropdown()),
                      SizedBox(width: 8),
                      Expanded(child: _buildSalesmanDropdown()),
                    ],
                  ),
                  SizedBox(height: 8),
                ],

                // BARIS 2: PERIODE & TAHUN
                Row(
                  children: [
                    Expanded(child: _buildDropdown(periode: true)),
                    SizedBox(width: 8),
                    Expanded(child: _buildDropdown(periode: false)),
                  ],
                ),
                SizedBox(height: 12),

                // TOMBOL
                ElevatedButton(
                  onPressed: _loadLaporan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    minimumSize: Size(double.infinity, 40),
                  ),
                  child: _isLoading
                      ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, size: 16),
                      SizedBox(width: 6),
                      Text('Tampilkan Laporan', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCabangDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedCabang,
            isExpanded: true,
            hint: Text('Pilih Cabang', style: TextStyle(fontSize: 12)),
            items: _listCabang.map((cabang) {
              return DropdownMenuItem<String>(
                value: cabang['cabang'],
                child: Text(
                  cabang['cabang'],
                  style: TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCabang = value;
                final selected = _listCabang.firstWhere(
                      (cabang) => cabang['cabang'] == value,
                  orElse: () => {},
                );
                _dbase = selected['dbase'];
                _listSalesman = [];
                _selectedSalesman = null;

                if (_dbase != null && _dbase!.isNotEmpty) {
                  _ambilSalesman(_dbase!);
                }
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSalesmanDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedSalesman,
            isExpanded: true,
            hint: Text('Pilih Salesman', style: TextStyle(fontSize: 12)),
            items: _listSalesman.map((salesman) {
              return DropdownMenuItem<String>(
                value: salesman['sls_kode'],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      salesman['sls_nama'] ?? salesman['sls_kode'],
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      salesman['sls_kode'],
                      style: TextStyle(fontSize: 10, color: _textSecondary),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedSalesman = value;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({required bool periode}) {
    return Container(
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: periode ? _selectedPeriode : _selectedTahun,
            isExpanded: true,
            icon: Icon(Icons.arrow_drop_down, color: _primaryColor, size: 20),
            style: TextStyle(fontSize: 12, color: _textPrimary),
            items: periode ? _getPeriodeItems() : _getTahunItems(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  if (periode) {
                    _selectedPeriode = value;
                  } else {
                    _selectedTahun = value;
                  }
                });
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari customer...',
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: _primaryColor, size: 18),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: Icon(Icons.clear, size: 16),
              onPressed: () {
                _searchController.clear();
                _filterLaporan('');
              },
            )
                : null,
          ),
          onChanged: _filterLaporan,
        ),
      ),
    );
  }

  Widget _buildLaporanList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: _filteredLaporan.length,
      itemBuilder: (context, index) {
        final laporan = _filteredLaporan[index];
        return _buildLaporanCard(laporan, index);
      },
    );
  }

  Widget _buildLaporanCard(LaporanEstimasi laporan, int index) {
    double progress = laporan.targetSales > 0 ? laporan.realisasiSales / laporan.targetSales : 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            // Header - Customer Info
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        laporan.namaCustomer,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(laporan.kodeCustomer, style: TextStyle(fontSize: 11, color: _textSecondary)),
                    ],
                  ),
                ),
                // Progress Indicator
                // Container(
                //   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                //   decoration: BoxDecoration(
                //     color: _getProgressColor(progress),
                //     borderRadius: BorderRadius.circular(12),
                //   ),
                //   child: Text(
                //     '${(progress * 100).toStringAsFixed(0)}%',
                //     style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                //   ),
                // ),
              ],
            ),
            SizedBox(height: 8),

            // Data Grid
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildDataItem('TARGET', laporan.targetSales, _textPrimary)),
                  Container(width: 1, height: 20, color: Colors.grey.shade300),
                  Expanded(child: _buildDataItem('ESTIMASI', laporan.estimasiSales, _primaryColor)),
                  Container(width: 1, height: 20, color: Colors.grey.shade300),
                  Expanded(child: _buildDataItem('REALISASI', laporan.realisasiSales, _getRealisasiColor(laporan))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: color)),
        SizedBox(height: 2),
        Text(_formatCurrency(value),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBottomSummary() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: _cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(child: _buildSummaryItem('TARGET', _totalTarget, _textPrimary)),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          Expanded(child: _buildSummaryItem('ESTIMASI', _totalEstimasi, _primaryColor)),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          Expanded(child: _buildSummaryItem('REALISASI', _totalRealisasi, _getTotalRealisasiColor())),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, int value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
          SizedBox(height: 2),
          Text(_formatCurrency(value),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: _primaryColor),
          SizedBox(height: 16),
          Text('Memuat Laporan...', style: TextStyle(color: _textPrimary)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 60, color: _textSecondary),
          SizedBox(height: 16),
          Text(
            _isSearching ? 'Data tidak ditemukan' : 'Tidak ada data laporan',
            style: TextStyle(fontSize: 16, color: _textPrimary),
          ),
          SizedBox(height: 8),
          Text(
            _isSearching
                ? 'Coba dengan kata kunci lain'
                : 'Pilih periode dan tahun lalu klik "Tampilkan Laporan"',
            style: TextStyle(fontSize: 12, color: _textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Helper Methods
  List<DropdownMenuItem<String>> _getPeriodeItems() {
    return [
      DropdownMenuItem(value: '1', child: Text('Januari')),
      DropdownMenuItem(value: '2', child: Text('Februari')),
      DropdownMenuItem(value: '3', child: Text('Maret')),
      DropdownMenuItem(value: '4', child: Text('April')),
      DropdownMenuItem(value: '5', child: Text('Mei')),
      DropdownMenuItem(value: '6', child: Text('Juni')),
      DropdownMenuItem(value: '7', child: Text('Juli')),
      DropdownMenuItem(value: '8', child: Text('Agustus')),
      DropdownMenuItem(value: '9', child: Text('September')),
      DropdownMenuItem(value: '10', child: Text('Oktober')),
      DropdownMenuItem(value: '11', child: Text('November')),
      DropdownMenuItem(value: '12', child: Text('Desember')),
    ];
  }

  List<DropdownMenuItem<String>> _getTahunItems() {
    int currentYear = DateTime.now().year;
    return [
      DropdownMenuItem(value: (currentYear - 1).toString(), child: Text((currentYear - 1).toString())),
      DropdownMenuItem(value: currentYear.toString(), child: Text(currentYear.toString())),
      DropdownMenuItem(value: (currentYear + 1).toString(), child: Text((currentYear + 1).toString())),
    ];
  }

  String _formatCurrency(int amount) {
    if (amount == 0) return 'Rp 0';
    return 'Rp ${NumberFormat('#,###').format(amount)}';
  }

  Color _getProgressColor(double progress) {
    if (progress >= 1.0) return Colors.green;
    if (progress >= 0.75) return Colors.blue;
    if (progress >= 0.5) return Colors.orange;
    return Colors.red;
  }

  Color _getRealisasiColor(LaporanEstimasi laporan) {
    if (laporan.targetSales == 0) return _textSecondary;
    double ratio = laporan.realisasiSales / laporan.targetSales;
    if (ratio >= 1.0) return Colors.green;
    if (ratio >= 0.8) return Colors.blue;
    if (ratio >= 0.6) return Colors.orange;
    return Colors.red;
  }

  Color _getTotalRealisasiColor() {
    if (_totalTarget == 0) return _textSecondary;
    double ratio = _totalRealisasi / _totalTarget;
    if (ratio >= 1.0) return Colors.green;
    if (ratio >= 0.8) return Colors.blue;
    if (ratio >= 0.6) return Colors.orange;
    return Colors.red;
  }
}

// Model untuk Laporan Estimasi
class LaporanEstimasi {
  final String kodeCustomer;
  final String namaCustomer;
  final int targetSales;
  final int estimasiSales;
  final int realisasiSales;

  LaporanEstimasi({
    required this.kodeCustomer,
    required this.namaCustomer,
    required this.targetSales,
    required this.estimasiSales,
    required this.realisasiSales,
  });

  factory LaporanEstimasi.fromJson(Map<String, dynamic> json) {
    return LaporanEstimasi(
      kodeCustomer: json['cus_kode'] ?? '',
      namaCustomer: json['cus_nama'] ?? '',
      targetSales: _safeToInt(json['target_sales']),
      estimasiSales: _safeToInt(json['estimasi_sales']),
      realisasiSales: _safeToInt(json['realisasi_sales']),
    );
  }

  static int _safeToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      try {
        final doubleValue = double.tryParse(value);
        return doubleValue?.round() ?? 0;
      } catch (e) {
        return 0;
      }
    }
    return 0;
  }
}