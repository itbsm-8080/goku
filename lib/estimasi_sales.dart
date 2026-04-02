import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';
import 'package:intl/intl.dart';

class EstimasiSales extends StatefulWidget {
  final String? dbase;
  final String? nama;
  final String? sls_kode;

  const EstimasiSales({
    super.key,
    this.dbase,
    this.nama,
    this.sls_kode,
  });

  @override
  State<EstimasiSales> createState() => _EstimasiSalesState();
}

class _EstimasiSalesState extends State<EstimasiSales> {
  // Controllers & Variables
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customerSearchController = TextEditingController();

  String _selectedPeriode = DateTime.now().month.toString();
  String _selectedTahun = DateTime.now().year.toString();
  bool _isLoading = false;
  String? _selectedCabang;
  String? _dbase;
  int? _status;
  String? _prefsDbase;

  // Data
  int _targetBulanan = 0;
  int _totalEstimasi = 0;
  int _totalTarget = 0;
  int _totalRealisasi = 0;
  double _persentase = 0.0;
  int _headerId = 0;
  bool _isLocked = false;
  bool _canEdit = true; // TAMBAH VARIABEL INI
  bool _dataLoaded = false;

  List<CustomerEstimasi> _listCustomers = [];
  List<CustomerEstimasi> _filteredCustomers = [];
  List<DataCustomer> _allCustomers = [];
  bool _isSearching = false;
  String _currentFilter = 'all';

  // Design Colors
  final Color _primaryColor = Colors.blue[800]!;
  final Color _accentColor = Colors.blue[700]!;
  final Color _backgroundColor = Color(0xFFF8FAFD);
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF2D3748);
  final Color _textSecondary = Color(0xFF718096);
  final Color _successColor = Color(0xFF48BB78);
  final Color _warningColor = Color(0xFFED8936);
  final Color _errorColor = Color(0xFFF56565);
  final Color _editColor = Colors.amber[700]!;
  final Color _deleteColor = Colors.red;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customerSearchController.dispose();
    super.dispose();
  }

  _getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _status = prefs.getInt("status");
        _prefsDbase = prefs.getString("dbase");
        _selectedCabang = prefs.getString("cabang");

        if (_status == 99) {
          _dbase = widget.dbase ?? _prefsDbase;
        } else {
          _dbase = _prefsDbase;
        }
      });

      await Future.delayed(Duration(milliseconds: 100));
      _loadEstimasiData();
    } catch (e) {
      print("Error in _getUserData: $e");
    }
  }

  bool _hasRequiredData() {
    final hasSlsKode = widget.sls_kode != null && widget.sls_kode!.isNotEmpty;
    final hasDbase = _dbase != null && _dbase!.isNotEmpty;
    return hasSlsKode && hasDbase;
  }

  _loadAllCustomers() async {
    try {
      if (!_hasRequiredData()) {
        print("Missing required data for loading customers");
        return;
      }

      final dbaseToUse = _dbase!;
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/estimasi-sales/customers"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": dbaseToUse,
          "sls_kode": widget.sls_kode!,
        },
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          setState(() {
            _allCustomers = (data['data']['customers'] as List)
                .map((item) => DataCustomer.fromJson(item))
                .toList();
          });
        }
      }
    } catch (e) {
      print("Error loading all customers: $e");
    }
  }

  _loadEstimasiData() async {
    if (!_hasRequiredData()) {
      print("Cannot load estimasi: Missing required data");
      _showSnackBar('Data tidak lengkap untuk memuat estimasi', _warningColor);
      return;
    }

    // RESET STATUS SEBELUM LOAD
    setState(() {
      _dataLoaded = false;
      _canEdit = true;
      _isLocked = false;
    });

    setState(() => _isLoading = true);

    try {
      final dbaseToUse = _dbase!;
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/estimasi-sales/load"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "sls_kode": widget.sls_kode!,
          "dbase": dbaseToUse,
          "periode": _selectedPeriode,
          "tahun": _selectedTahun,
        },
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final result = data['data'];
          setState(() {
            _targetBulanan = CustomerEstimasi._safeToInt(result['target_bulanan']);
            _headerId = result['header_id'] ?? 0;
            _isLocked = result['is_locked'] == 1;
            _canEdit = result['can_edit'] ?? true;
            _dataLoaded = true; // DATA SUDAH DILOAD

            _listCustomers = (result['customers'] as List)
                .map((item) => CustomerEstimasi.fromJson(item))
                .toList();
            _filteredCustomers = List.from(_listCustomers);
            _calculateTotals();
          });
          _loadAllCustomers();
        } else {
          throw Exception(data['message'] ?? 'Failed to load data');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      print("Error loading estimasi data: $e");
      _showSnackBar('Gagal memuat data estimasi: ${e.toString()}', _errorColor);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _calculateTotals() {
    _totalEstimasi = _listCustomers.fold(0, (sum, customer) => sum + customer.estimasiSales);
    _totalTarget = _listCustomers.fold(0, (sum, customer) => sum + customer.targetSales);
    _totalRealisasi = _listCustomers.fold(0, (sum, customer) => sum + customer.realisasiSales);
    _persentase = _targetBulanan > 0 ? (_totalTarget / _targetBulanan) * 100 : 0;
  }

  void _filterCustomers(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _filteredCustomers = _applyFilter(_listCustomers, _currentFilter);
      } else {
        final filtered = _listCustomers.where((customer) {
          final customerName = customer.namaCustomer.toLowerCase();
          final customerCode = customer.kodeCustomer.toLowerCase();
          final searchLower = query.toLowerCase();
          return customerName.contains(searchLower) || customerCode.contains(searchLower);
        }).toList();
        _filteredCustomers = _applyFilter(filtered, _currentFilter);
      }
    });
  }

  List<CustomerEstimasi> _applyFilter(List<CustomerEstimasi> list, String filter) {
    switch (filter) {
      case 'uninput':
        return list.where((c) => c.estimasiSales == 0 && c.targetSales == 0).toList();
      case 'input':
        return list.where((c) => c.estimasiSales > 0 || c.targetSales > 0).toList();
      case 'below':
        return list.where((c) => c.estimasiSales < c.targetSales && c.targetSales > 0).toList();
      case 'achieved':
        return list.where((c) => c.estimasiSales >= c.targetSales && c.targetSales > 0).toList();
      default:
        return list;
    }
  }

  void _updateEstimasi(int index, int newEstimasi) {
    setState(() {
      _filteredCustomers[index].estimasiSales = newEstimasi;
      final mainIndex = _listCustomers.indexWhere((c) => c.kodeCustomer == _filteredCustomers[index].kodeCustomer);
      if (mainIndex != -1) {
        _listCustomers[mainIndex].estimasiSales = newEstimasi;
      }
      _calculateTotals();
    });
  }

  void _updateTarget(int index, int newTarget) {
    setState(() {
      _filteredCustomers[index].targetSales = newTarget;
      final mainIndex = _listCustomers.indexWhere((c) => c.kodeCustomer == _filteredCustomers[index].kodeCustomer);
      if (mainIndex != -1) {
        _listCustomers[mainIndex].targetSales = newTarget;
      }
      _calculateTotals();
    });
  }

  void _addNewCustomer(DataCustomer selectedCustomer, int target, int estimasi, int avgSales) {
    bool alreadyExists = _listCustomers.any((c) => c.kodeCustomer == selectedCustomer.cusKode);
    if (alreadyExists) {
      _showSnackBar('Customer sudah ada dalam list', _warningColor);
      return;
    }

    setState(() {
      _listCustomers.add(CustomerEstimasi(
        esdEshId: _headerId,
        kodeCustomer: selectedCustomer.cusKode,
        namaCustomer: selectedCustomer.cusNama,
        targetSales: target,
        avgSales: avgSales,
        estimasiSales: estimasi,
        realisasiSales: 0,
      ));
      _filteredCustomers = _applyFilter(_listCustomers, _currentFilter);
      _calculateTotals();
    });
    _showSnackBar('Customer berhasil ditambahkan', _successColor);
  }

  Future<void> _saveEstimasi() async {
    if (_isLocked) {
      _showSnackBar('Data sudah dikunci dan tidak dapat diubah', _warningColor);
      return;
    }

    if (!_hasRequiredData()) {
      _showSnackBar('Data tidak lengkap untuk menyimpan estimasi', _errorColor);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final dbaseToUse = _dbase!;
      final estimasiData = _listCustomers.map((c) {
        return {
          'esd_cus_kode': c.kodeCustomer,
          'esd_targetsales': c.targetSales,
          'esd_estimasisales': c.estimasiSales,
          'esd_avgsales': c.avgSales,
          'esd_realisasisales': c.realisasiSales,
          'esd_targetinkaso': c.targetInkaso,
          'esd_estimasiinkaso': c.estimasiInkaso,
          'esd_realisasiinkaso': c.realisasiInkaso,
        };
      }).toList();

      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/estimasi-sales/save"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "sls_kode": widget.sls_kode!,
          "dbase": dbaseToUse,
          "periode": _selectedPeriode,
          "tahun": _selectedTahun,
          "header_id": _headerId,
          "estimasi": estimasiData,
        }),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          final responseData = result['data'];
          if (responseData != null && responseData['header_id'] != null) {
            setState(() => _headerId = responseData['header_id']);
          }
          _showSnackBar(result['message'] ?? 'Estimasi berhasil disimpan', _successColor);
        } else {
          throw Exception(result['message'] ?? 'Save failed');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      print("Error saving estimasi: $e");
      _showSnackBar('Gagal menyimpan estimasi: ${e.toString()}', _errorColor);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          // Fixed Header
          _buildFixedHeader(),

          // Search & Filter Section
          _buildSearchFilterSection(),

          // Customer List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredCustomers.isEmpty
                ? _buildEmptyState()
                : _buildCustomerList(),
          ),

          // Bottom Summary
          _buildBottomSummaryBar(),
        ],
      ),

      // SEMBUNYIKAN FAB JIKA TIDAK BISA EDIT
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 70),
        child: _dataLoaded && _listCustomers.isNotEmpty && _canEdit && !_isLocked
            ? _buildFAB()
            : null,
      ),
    );
  }

  Widget _buildFixedHeader() {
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Estimasi Sales",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchFilterSection() {
    return Padding(
      padding: EdgeInsets.all(12), // KECILKAN PADDING UTAMA
      child: Column(
        children: [
          // Period Selection - CARD YANG DINAIKAN & DIPERKECIL
          Container(
            padding: EdgeInsets.all(12), // KECILKAN PADDING INTERNAL
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(12), // KECILKAN BORDER RADIUS
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6, // KECILKAN BLUR
                  offset: Offset(0, 1), // KECILKAN OFFSET
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildDropdown(periode: true)),
                    SizedBox(width: 6), // KECILKAN SPACING
                    Expanded(child: _buildDropdown(periode: false)),
                  ],
                ),
                SizedBox(height: 6), // KECILKAN SPACING
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _loadEstimasiData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 8), // KECILKAN PADDING
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isLoading
                            ? SizedBox(height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh, size: 14), // KECILKAN ICON
                            SizedBox(width: 4), // KECILKAN SPACING
                            Text('Load', style: TextStyle(fontSize: 12)), // KECILKAN FONT
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 6), // KECILKAN SPACING
                    if (_dataLoaded && _canEdit && !_isLocked)
                      Expanded(child: _buildSmallButton(
                        icon: Icons.person_add_alt_1,
                        text: 'Tambah',
                        onPressed: _showAddCustomerModal,
                        color: _successColor,
                      )),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 4), // KECILKAN SPACING

          // Progress Card - DIPERKECIL
          Container(
            padding: EdgeInsets.all(10), // KECILKAN PADDING
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, _accentColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10), // KECILKAN BORDER RADIUS
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Target',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600), // KECILKAN FONT
                    ),
                    Text(
                      _formatCurrency(_targetBulanan),
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold), // KECILKAN FONT
                    ),
                  ],
                ),
                SizedBox(height: 4), // KECILKAN SPACING
                Stack(
                  children: [
                    Container(
                      height: 4, // KECILKAN TINGGI PROGRESS BAR
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Container(
                      height: 4, // KECILKAN TINGGI PROGRESS BAR
                      width: MediaQuery.of(context).size.width * (_persentase / 100).clamp(0.0, 1.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2), // KECILKAN SPACING
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_persentase.toStringAsFixed(1)}%',
                      style: TextStyle(color: Colors.white, fontSize: 9), // KECILKAN FONT
                    ),
                    Text(
                      '${_formatCurrency(_totalTarget)} / ${_formatCurrency(_targetBulanan)}',
                      style: TextStyle(color: Colors.white, fontSize: 9), // KECILKAN FONT
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 8), // KECILKAN SPACING

          // Search Bar - DIPERKECIL
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10), // KECILKAN PADDING
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(10), // KECILKAN BORDER RADIUS
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 3, // KECILKAN BLUR
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari customer...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12), // SESUAIKAN PADDING
                prefixIcon: Icon(Icons.search, color: _primaryColor, size: 18), // KECILKAN ICON
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear, size: 16), // KECILKAN ICON
                  onPressed: () {
                    _searchController.clear();
                    _filterCustomers('');
                  },
                )
                    : null,
              ),
              onChanged: _filterCustomers,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallButton({required IconData icon, required String text, required Function onPressed, required Color color}) {
    return ElevatedButton(
      onPressed: onPressed as void Function()?,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 6), // LEBIH KECIL
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 12), // LEBIH KECIL
          SizedBox(width: 4), // LEBIH KECIL
          Text(text, style: TextStyle(fontSize: 11)), // LEBIH KECIL
        ],
      ),
    );
  }

  Widget _buildDropdown({required bool periode}) {
    return Container(
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: periode ? _selectedPeriode : _selectedTahun,
            isExpanded: true,
            icon: Icon(Icons.arrow_drop_down, color: _primaryColor),
            style: TextStyle(fontSize: 13, color: _textPrimary),
            items: (periode ? _getPeriodeItems() : _getTahunItems()),
            // PERUBAHAN: SELALU BISA MENGUBAH PERIODE, TIDAK TERGANTUNG _canEdit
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
      DropdownMenuItem(value: (currentYear - 2).toString(), child: Text((currentYear - 2).toString())),
      DropdownMenuItem(value: (currentYear - 1).toString(), child: Text((currentYear - 1).toString())),
      DropdownMenuItem(value: currentYear.toString(), child: Text(currentYear.toString())),
      DropdownMenuItem(value: (currentYear + 1).toString(), child: Text((currentYear + 1).toString())),
      DropdownMenuItem(value: (currentYear + 2).toString(), child: Text((currentYear + 2).toString())),
    ];
  }

  Widget _buildButton({required IconData icon, required String text, required Function onPressed, required Color color, bool? alwaysEnabled}) {
    return ElevatedButton(
      // PERUBAHAN: TOMBOL LOAD SELALU AKTIF (alwaysEnabled = true)
      onPressed: (alwaysEnabled == true) ? onPressed as void Function()? : (_isLocked ? null : onPressed as void Function()?),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: _isLoading && text == 'Load'
          ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildCustomerList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: _filteredCustomers.length,
      itemBuilder: (context, index) {
        final customer = _filteredCustomers[index];
        return _buildCustomerCard(customer, index);
      },
    );
  }

  Widget _buildCustomerCard(CustomerEstimasi customer, int index) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.namaCustomer,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(customer.kodeCustomer, style: TextStyle(fontSize: 11, color: _textSecondary)),
                    ],
                  ),
                ),
                // SEMBUNYIKAN TOMBOL JIKA TIDAK BISA EDIT
                if (_canEdit && !_isLocked)
                  Row(
                    children: [
                      // Edit Button - Kuning
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _editColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.edit, size: 16, color: _editColor),
                          onPressed: () => _showQuickEditSheet(customer, index),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      SizedBox(width: 6),
                      // Delete Button - Merah
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _deleteColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.delete, size: 16, color: _deleteColor),
                          onPressed: () => _showDeleteConfirmation(customer, index),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildDataItem('TARGET', customer.targetSales, _textPrimary)),
                  Container(width: 1, height: 20, color: Colors.grey.shade300),
                  Expanded(child: _buildDataItem('ESTIMASI', customer.estimasiSales, _primaryColor)),
                  Container(width: 1, height: 20, color: Colors.grey.shade300),
                  Expanded(child: _buildDataItem('AVG', customer.avgSales, _warningColor)),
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

  Widget _buildBottomSummaryBar() {
    return Container(
      height: 50, // KECILKAN TINGGI DARI 70 KE 50
      decoration: BoxDecoration(
        color: _cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6, // KECILKAN BLUR
            offset: Offset(0, -1), // KECILKAN OFFSET
          ),
        ],
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSmallBottomBarItem(
              label: 'Total Target',
              value: _totalTarget,
              icon: Icons.flag,
              color: _primaryColor,
            ),
          ),
          Container(
            width: 1,
            height: 30, // KECILKAN TINGGI SEPARATOR
            color: Colors.grey.shade300,
          ),
          Expanded(
            child: _buildSmallBottomBarItem(
              label: 'Total Estimasi',
              value: _totalEstimasi,
              icon: Icons.analytics,
              color: _totalEstimasi >= _totalTarget ? _successColor : _warningColor,
            ),
          ),
        ],
      ),
    );
  }

// FUNCTION BARU UNTUK BOTTOM BAR YANG LEBIH KECIL
  Widget _buildSmallBottomBarItem({
    required String label,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), // KECILKAN PADDING
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 12, // KECILKAN ICON
                color: color,
              ),
              SizedBox(width: 4), // KECILKAN SPACING
              Text(
                label,
                style: TextStyle(
                  fontSize: 10, // KECILKAN FONT
                  fontWeight: FontWeight.w600,
                  color: _textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2), // KECILKAN SPACING
          Text(
            _formatCurrency(value),
            style: TextStyle(
              fontSize: 12, // KECILKAN FONT
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBarItem({
    required String label,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: color,
              ),
              SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            _formatCurrency(value),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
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
          Text('Memuat Data...', style: TextStyle(color: _textPrimary)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_alt_outlined, size: 60, color: _textSecondary),
          SizedBox(height: 16),
          Text(
            _isSearching ? 'Customer tidak ditemukan' : 'Tidak ada data customer',
            style: TextStyle(fontSize: 16, color: _textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: _saveEstimasi,
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: _isLoading
            ? SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Icon(Icons.save),
        label: Text('Simpan', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showQuickEditSheet(CustomerEstimasi customer, int index) {
    if (_isLocked || !_canEdit) {
      _showSnackBar('Data sudah dikunci dan tidak dapat diubah', _warningColor);
      return;
    }

    TextEditingController targetController = TextEditingController(
        text: customer.targetSales == 0 ? '' : customer.targetSales.toString()
    );
    TextEditingController estimasiController = TextEditingController(
        text: customer.estimasiSales == 0 ? '' : customer.estimasiSales.toString()
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primaryColor, _accentColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: _primaryColor, size: 18),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.namaCustomer,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            customer.kodeCustomer,
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person_outline, size: 14, color: _textSecondary),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(customer.namaCustomer, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                  Text(customer.kodeCustomer, style: TextStyle(fontSize: 10, color: _textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                      TextField(
                        controller: targetController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Target Sales',
                          prefixIcon: Icon(Icons.flag, color: _primaryColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      SizedBox(height: 12),
                      TextField(
                        controller: estimasiController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Estimasi Sales',
                          prefixIcon: Icon(Icons.analytics, color: _primaryColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.trending_up, size: 18, color: _warningColor),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Avg Sales', style: TextStyle(fontSize: 11, color: _warningColor)),
                                  Text(_formatCurrency(customer.avgSales), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _warningColor)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Batal'),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final target = int.tryParse(targetController.text) ?? 0;
                                final estimasi = int.tryParse(estimasiController.text) ?? 0;
                                _updateTarget(index, target);
                                _updateEstimasi(index, estimasi);
                                Navigator.pop(context);
                              },
                              child: Text('Simpan'),
                              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddCustomerModal() {
    if (_isLocked || !_canEdit) {
      _showSnackBar('Data sudah dikunci dan tidak dapat ditambah customer', _warningColor);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddCustomerModalContent(
        primaryColor: _primaryColor,
        allCustomers: _allCustomers,
        onAddCustomer: _addNewCustomer,
        loadAvgSales: _loadAvgSalesForCustomer,
        textPrimary: _textPrimary,
        textSecondary: _textSecondary,
        successColor: _successColor,
        warningColor: _warningColor,
      ),
    );
  }

  Future<int> _loadAvgSalesForCustomer(String customerCode) async {
    try {
      if (!_hasRequiredData()) {
        return 0;
      }

      final dbaseToUse = _dbase!;
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/estimasi-sales/avg-sales"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": dbaseToUse,
          "sls_kode": widget.sls_kode!,
          "customer_kode": customerCode,
          "periode": _selectedPeriode,
          "tahun": _selectedTahun,
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data']['avg_sales'] ?? 0;
        }
      }
    } catch (e) {
      print("Error loading avg sales: $e");
    }
    return 0;
  }

  void _showDeleteConfirmation(CustomerEstimasi customer, int index) {
    if (_isLocked || !_canEdit) {
      _showSnackBar('Data sudah dikunci dan tidak dapat dihapus', _warningColor);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: _warningColor),
            SizedBox(width: 8),
            Text('Hapus Customer'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Apakah Anda yakin ingin menghapus:'),
            SizedBox(height: 8),
            Text(customer.namaCustomer, style: TextStyle(fontWeight: FontWeight.bold)),
            Text(customer.kodeCustomer, style: TextStyle(fontSize: 12, color: _textSecondary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteCustomer(index);
            },
            style: ElevatedButton.styleFrom(backgroundColor: _deleteColor),
            child: Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _deleteCustomer(int index) {
    setState(() {
      final deletedCustomer = _filteredCustomers[index];
      _filteredCustomers.removeAt(index);
      _listCustomers.removeWhere((c) => c.kodeCustomer == deletedCustomer.kodeCustomer);
      _calculateTotals();
    });
    _showSnackBar('Customer berhasil dihapus', _successColor);
  }

  String _formatCurrency(int amount) {
    if (amount == 0) return 'Rp 0';
    return 'Rp ${NumberFormat('#,###').format(amount)}';
  }
}

class _AddCustomerModalContent extends StatefulWidget {
  final Color primaryColor;
  final List<DataCustomer> allCustomers;
  final Function(DataCustomer, int, int, int) onAddCustomer;
  final Future<int> Function(String) loadAvgSales;
  final Color textPrimary;
  final Color textSecondary;
  final Color successColor;
  final Color warningColor;

  const _AddCustomerModalContent({
    required this.primaryColor,
    required this.allCustomers,
    required this.onAddCustomer,
    required this.loadAvgSales,
    required this.textPrimary,
    required this.textSecondary,
    required this.successColor,
    required this.warningColor,
  });

  @override
  __AddCustomerModalContentState createState() => __AddCustomerModalContentState();
}

class __AddCustomerModalContentState extends State<_AddCustomerModalContent> {
  final TextEditingController _customerSearchController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _estimasiController = TextEditingController();

  DataCustomer? _selectedCustomer;
  List<DataCustomer> _filteredCustomers = [];
  int _selectedAvgSales = 0;

  @override
  void initState() {
    super.initState();
    _filteredCustomers = widget.allCustomers;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.primaryColor, Colors.blue[700]!],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.person_add, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  'Tambah Customer',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          if (_selectedCustomer == null) ...[
            Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                controller: _customerSearchController,
                decoration: InputDecoration(
                  hintText: 'Cari customer...',
                  prefixIcon: Icon(Icons.search, color: widget.primaryColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (value) => setState(() {
                  _filteredCustomers = widget.allCustomers.where((customer) {
                    final name = customer.cusNama.toLowerCase();
                    final code = customer.cusKode.toLowerCase();
                    final search = value.toLowerCase();
                    return name.contains(search) || code.contains(search);
                  }).toList();
                }),
              ),
            ),
          ],
          Expanded(
            child: _selectedCustomer == null ? _buildCustomerList() : _buildInputSection(),
          ),
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Batal'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _selectedCustomer == null ? null : _addCustomer,
                    child: Text('Tambah Customer'),
                    style: ElevatedButton.styleFrom(backgroundColor: widget.primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerList() {
    return ListView.builder(
      itemCount: _filteredCustomers.length,
      itemBuilder: (context, index) {
        final customer = _filteredCustomers[index];
        return ListTile(
          leading: CircleAvatar(child: Icon(Icons.person)),
          title: Text(customer.cusNama),
          subtitle: Text(customer.cusKode),
          trailing: _selectedCustomer?.cusKode == customer.cusKode ? Icon(Icons.check, color: widget.primaryColor) : null,
          onTap: () => _selectCustomer(customer),
        );
      },
    );
  }

  Widget _buildInputSection() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                CircleAvatar(child: Icon(Icons.person)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_selectedCustomer!.cusNama, style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(_selectedCustomer!.cusKode, style: TextStyle(fontSize: 12, color: widget.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.trending_up, color: widget.primaryColor),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Avg Sales', style: TextStyle(fontSize: 12, color: widget.primaryColor)),
                      Text(_formatCurrency(_selectedAvgSales), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: widget.primaryColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _targetController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Target Sales',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _estimasiController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Estimasi Sales',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  void _selectCustomer(DataCustomer customer) async {
    setState(() {
      _selectedCustomer = customer;
    });
    final avgSales = await widget.loadAvgSales(customer.cusKode);
    setState(() => _selectedAvgSales = avgSales);
  }

  void _addCustomer() {
    final target = int.tryParse(_targetController.text) ?? 0;
    final estimasi = int.tryParse(_estimasiController.text) ?? 0;
    widget.onAddCustomer(_selectedCustomer!, target, estimasi, _selectedAvgSales);
    Navigator.pop(context);
  }

  String _formatCurrency(int amount) => 'Rp ${NumberFormat('#,###').format(amount)}';
}

class CustomerEstimasi {
  int esdEshId;
  final String kodeCustomer;
  final String namaCustomer;
  int targetSales;
  int avgSales;
  int estimasiSales;
  int realisasiSales;
  int targetInkaso;
  int estimasiInkaso;
  int realisasiInkaso;

  CustomerEstimasi({
    required this.esdEshId,
    required this.kodeCustomer,
    required this.namaCustomer,
    required this.targetSales,
    required this.avgSales,
    required this.estimasiSales,
    required this.realisasiSales,
    this.targetInkaso = 0,
    this.estimasiInkaso = 0,
    this.realisasiInkaso = 0,
  });

  factory CustomerEstimasi.fromJson(Map<String, dynamic> json) {
    return CustomerEstimasi(
      esdEshId: (json['esd_esh_id'] ?? 0).toInt(),
      kodeCustomer: json['esd_cus_kode'] ?? '',
      namaCustomer: json['nama_customer'] ?? '',
      targetSales: _safeToInt(json['esd_targetsales']),
      avgSales: _safeToInt(json['esd_avgsales']),
      estimasiSales: _safeToInt(json['esd_estimasisales']),
      realisasiSales: _safeToInt(json['esd_realisasisales']),
      targetInkaso: _safeToInt(json['esd_targetinkaso']),
      estimasiInkaso: _safeToInt(json['esd_estimasiinkaso']),
      realisasiInkaso: _safeToInt(json['esd_realisasiinkaso']),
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

class DataCustomer {
  final String cusKode;
  final String cusNama;
  final String? golongan;

  DataCustomer({
    required this.cusKode,
    required this.cusNama,
    this.golongan,
  });

  factory DataCustomer.fromJson(Map<String, dynamic> json) {
    return DataCustomer(
      cusKode: json['cus_kode'] ?? '',
      cusNama: json['cus_nama'] ?? '',
      golongan: json['gc_nama'],
    );
  }
}