import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'config/app_config.dart';
import 'models/customer_model.dart';
import 'models/project_models.dart';
import 'package:goku/models/customer_model.dart';

class ProjectForm extends StatefulWidget {
  final String? dbase;
  final String? user;
  final VoidCallback onProjectSaved;

  const ProjectForm({
    super.key,
    this.dbase,
    this.user,
    required this.onProjectSaved,
  });

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final Color _primaryColor = Colors.blue[800]!;
  final Color _accentColor = Colors.blue[700]!;
  final Color _backgroundColor = Color(0xFFF8FAFD);
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF2D3748);
  final Color _textSecondary = Color(0xFF718096);
  final Color _successColor = Color(0xFF48BB78);
  final Color _errorColor = Color(0xFFF56565);
  final Color _warningColor = Color(0xFFED8936);

  final TextEditingController _nomorController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _groupPFController = TextEditingController();
  final TextEditingController _searchCustomerController = TextEditingController();
  final TextEditingController _searchGroupPFController = TextEditingController();

  String? _selectedCustomerCode;
  int? _selectedGroupPFCode;
  List<DataCustomer> _customerList = [];
  List<DataCustomer> _filteredCustomerList = [];
  List<DataGroupPF> _groupPFList = [];
  List<DataGroupPF> _filteredGroupPFList = [];
  bool _isLoading = false;
  bool _isLoadingCustomer = false;
  bool _isLoadingGroupPF = false;
  bool _isGeneratingNumber = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    _tanggalController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _nomorController.text = '...';

    await Future.wait([
      _loadCustomerList(),
      _loadGroupPFList(),
    ]);
  }

  Future<void> _loadGroupPFList() async {
    setState(() {
      _isLoadingGroupPF = true;
    });

    try {
      final selectedDate = DateTime.tryParse(_tanggalController.text);
      final targetDate = selectedDate ?? DateTime.now();

      final periode = targetDate.month;
      final tahun = targetDate.year;

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/grouppf'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "periode": periode.toString(),
          "tahun": tahun.toString(),
          "search": ""
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          List<DataGroupPF> groupPFList = [];
          for (var item in result['data']) {
            groupPFList.add(DataGroupPF.fromJson(item));
          }
          setState(() {
            _groupPFList = groupPFList;
            _filteredGroupPFList = groupPFList;
          });
        }
      }
    } catch (e) {
      print('Error loading Group Produk: $e');
      _showSnackBar('Gagal memuat data Group Produk', _errorColor);
    } finally {
      setState(() {
        _isLoadingGroupPF = false;
      });
    }
  }

  Future<void> _reloadGroupPFBasedOnDate() async {
    if (_tanggalController.text.isEmpty) return;

    setState(() {
      _isLoadingGroupPF = true;
      _groupPFList.clear();
      _filteredGroupPFList.clear();
      _groupPFController.clear();
      _selectedGroupPFCode = null;
    });

    await _loadGroupPFList();
  }

  Future<String?> _generateProjectNumber() async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/generate'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          return result['data']['kodeProject'];
        }
      }
      return null;
    } catch (e) {
      print('Error generating project number: $e');
      return null;
    }
  }

  Future<void> _cariCustomer(String query) async {
    if (query.isEmpty) {
      setState(() {
        _filteredCustomerList = _customerList;
      });
      return;
    }

    setState(() {
      _isLoadingCustomer = true;
    });

    try {
      if (widget.dbase == null) return;

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/customer/cari'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": widget.dbase!,
          "cus_nama": query
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          List<DataCustomer> searchResults = [];
          for (var element in result['data']) {
            searchResults.add(DataCustomer(
              cusKode: element['Cus_kode']?.toString() ?? '',
              cusNama: element['Cus_nama']?.toString() ?? '',
              cusAlamat: element['Cus_alamat']?.toString() ?? '',
              cusKota: element['Cus_kota']?.toString() ?? '',
              cusFax: element['Cus_fax']?.toString() ?? '',
              cusTelp: element['Cus_telp']?.toString() ?? '',
              cusCp: element['Cus_CP']?.toString() ?? '',
              cusEmail: element['cus_email']?.toString() ?? '',
              cusPiutang: element['Cus_piutang']?.toString() ?? '',
              cusJcKode: element['cus_jc_kode']?.toString() ?? '',
              cusTop: element['cus_top']?.toString() ?? '',
              cusShipaddress: element['cus_shipaddress']?.toString() ?? '',
              cusNpwp: element['cus_npwp']?.toString() ?? '',
              cusNamanpwp: element['cus_namanpwp']?.toString() ?? '',
              cusAlamatnpwp: element['cus_alamatnpwp']?.toString() ?? '',
              cusKotanpwp: element['cus_kotanpwp']?.toString() ?? '',
              dateCreate: element['date_create']?.toString() ?? '',
              dateModified: element['date_modified']?.toString() ?? '',
              userCreate: element['user_create']?.toString() ?? '',
              userModified: element['user_modified']?.toString() ?? '',
              cusCabang: element['cus_cabang']?.toString() ?? '',
              cusGcKode: element['cus_gc_kode']?.toString() ?? '',
              cusLocked: element['cus_locked'],
            ));
          }

          print("🔍 Search found ${searchResults.length} customers for '$query'");

          setState(() {
            _filteredCustomerList = searchResults;
          });
        }
      }
    } catch (e) {
      print('Error searching customers: $e');
      // Fallback ke filter lokal
      _filterCustomerLocally(query);
    } finally {
      setState(() {
        _isLoadingCustomer = false;
      });
    }
  }

  void _filterCustomerLocally(String query) {
    setState(() {
      _filteredCustomerList = _customerList.where((customer) {
        final name = customer.cusNama?.toLowerCase() ?? '';
        final code = customer.cusKode?.toLowerCase() ?? '';
        final searchLower = query.toLowerCase();
        return name.contains(searchLower) || code.contains(searchLower);
      }).toList();
    });
  }

  Future<void> _loadCustomerList() async {
    if (widget.dbase == null) return;

    setState(() {
      _isLoadingCustomer = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/customer'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"dbase": widget.dbase!},
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          List<DataCustomer> customers = [];
          for (var element in result['data']) {
            customers.add(DataCustomer(
              cusKode: element['Cus_kode']?.toString() ?? '',
              cusNama: element['Cus_nama']?.toString() ?? '',
              cusAlamat: element['Cus_alamat']?.toString() ?? '',
              cusKota: element['Cus_kota']?.toString() ?? '',
              cusFax: element['Cus_fax']?.toString() ?? '',
              cusTelp: element['Cus_telp']?.toString() ?? '',
              cusCp: element['Cus_CP']?.toString() ?? '',
              cusEmail: element['cus_email']?.toString() ?? '',
              cusPiutang: element['Cus_piutang']?.toString() ?? '',
              cusJcKode: element['cus_jc_kode']?.toString() ?? '',
              cusTop: element['cus_top']?.toString() ?? '',
              cusShipaddress: element['cus_shipaddress']?.toString() ?? '',
              cusNpwp: element['cus_npwp']?.toString() ?? '',
              cusNamanpwp: element['cus_namanpwp']?.toString() ?? '',
              cusAlamatnpwp: element['cus_alamatnpwp']?.toString() ?? '',
              cusKotanpwp: element['cus_kotanpwp']?.toString() ?? '',
              dateCreate: element['date_create']?.toString() ?? '',
              dateModified: element['date_modified']?.toString() ?? '',
              userCreate: element['user_create']?.toString() ?? '',
              userModified: element['user_modified']?.toString() ?? '',
              cusCabang: element['cus_cabang']?.toString() ?? '',
              cusGcKode: element['cus_gc_kode']?.toString() ?? '',
              cusLocked: element['cus_locked'],
            ));
          }

          print("✅ Loaded ${customers.length} customers from /customer API");

          setState(() {
            _customerList = customers;
            _filteredCustomerList = customers;
          });
        }
      }
    } catch (e) {
      print('Error loading customers from /customer: $e');

      try {
        final fallbackResponse = await http.post(
          Uri.parse('${AppConfig.baseUrl}/so/customer'),
          headers: {"Content-Type": "application/x-www-form-urlencoded"},
          body: {"dbase": widget.dbase!},
        ).timeout(Duration(seconds: 5));

        if (fallbackResponse.statusCode == 200) {
          final fallbackResult = jsonDecode(fallbackResponse.body);
          if (fallbackResult['success'] == true) {
            List<DataCustomer> customers = [];
            for (var element in fallbackResult['data']) {
              customers.add(DataCustomer(
                cusKode: element['Cus_kode']?.toString() ?? '',
                cusNama: element['Cus_nama']?.toString() ?? '',
                cusAlamat: element['Cus_alamat']?.toString() ?? '',
                cusKota: element['Cus_kota']?.toString() ?? '',
                cusFax: element['Cus_fax']?.toString() ?? '',
                cusTelp: element['Cus_telp']?.toString() ?? '',
                cusCp: element['Cus_CP']?.toString() ?? '',
                cusEmail: element['cus_email']?.toString() ?? '',
                cusPiutang: element['Cus_piutang']?.toString() ?? '',
                cusJcKode: element['cus_jc_kode']?.toString() ?? '',
                cusTop: element['cus_top']?.toString() ?? '',
                cusShipaddress: element['cus_shipaddress']?.toString() ?? '',
                cusNpwp: element['cus_npwp']?.toString() ?? '',
                cusNamanpwp: element['cus_namanpwp']?.toString() ?? '',
                cusAlamatnpwp: element['cus_alamatnpwp']?.toString() ?? '',
                cusKotanpwp: element['cus_kotanpwp']?.toString() ?? '',
                dateCreate: element['date_create']?.toString() ?? '',
                dateModified: element['date_modified']?.toString() ?? '',
                userCreate: element['user_create']?.toString() ?? '',
                userModified: element['user_modified']?.toString() ?? '',
                cusCabang: element['cus_cabang']?.toString() ?? '',
                cusGcKode: element['cus_gc_kode']?.toString() ?? '',
                cusLocked: element['cus_locked'],
              ));
            }

            print("✅ Loaded ${customers.length} customers from /so/customer (fallback)");

            setState(() {
              _customerList = customers;
              _filteredCustomerList = customers;
            });
          }
        }
      } catch (fallbackError) {
        print('Fallback also failed: $fallbackError');
      }
    } finally {
      setState(() {
        _isLoadingCustomer = false;
      });
    }
  }

  // Future<void> _searchGroupPF(String query) async {
  //   setState(() {
  //     _isLoadingGroupPF = true;
  //   });
  //
  //   try {
  //     final now = DateTime.now();
  //     final response = await http.post(
  //       Uri.parse('${AppConfig.baseUrl}/project/grouppf'),
  //       headers: {"Content-Type": "application/x-www-form-urlencoded"},
  //       body: {
  //         "periode": now.month.toString(),
  //         "tahun": now.year.toString(),
  //         "search": query
  //       },
  //     ).timeout(Duration(seconds: 10));
  //
  //     if (response.statusCode == 200) {
  //       final result = jsonDecode(response.body);
  //       if (result['success'] == true) {
  //         List<DataGroupPF> groupPFList = [];
  //         for (var item in result['data']) {
  //           groupPFList.add(DataGroupPF.fromJson(item));
  //         }
  //         setState(() {
  //           _groupPFList = groupPFList;
  //           _filteredGroupPFList = groupPFList;
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     print('Error searching Group Produk: $e');
  //     _showSnackBar('Gagal memuat data Group Produk', _errorColor);
  //   } finally {
  //     setState(() {
  //       _isLoadingGroupPF = false;
  //     });
  //   }
  // }

  void _searchGroupPF(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredGroupPFList = _groupPFList;
      });
    } else {
      setState(() {
        _filteredGroupPFList = _groupPFList.where((groupPF) {
          final name = groupPF.namaGrouppf.toLowerCase();
          return name.contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  void _searchCustomer(String query) {
    setState(() {
      _filteredCustomerList = _customerList.where((customer) {
        final name = customer.cusNama?.toLowerCase() ?? '';
        final code = customer.cusKode?.toLowerCase() ?? '';
        return name.contains(query.toLowerCase()) ||
            code.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _showCustomerDialog() {
    _searchCustomerController.clear();
    setState(() {
      _filteredCustomerList = _customerList;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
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
                  Icon(Icons.person_search, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'Pilih Customer',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(Icons.search, color: _primaryColor),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchCustomerController,
                        decoration: InputDecoration(
                          hintText: 'Cari customer...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.only(right: 12),
                        ),
                        onChanged: (value) {
                          _cariCustomer(value);
                        },
                      ),
                    ),
                    if (_searchCustomerController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.clear, size: 18, color: _textSecondary),
                        onPressed: () {
                          _searchCustomerController.clear();
                          setState(() {
                            _filteredCustomerList = _customerList;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            if (_isLoadingCustomer)
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primaryColor,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Mencari customer...',
                      style: TextStyle(color: _textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _filteredCustomerList.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_off, size: 48, color: _textSecondary),
                    SizedBox(height: 12),
                    Text(
                      _searchCustomerController.text.isEmpty
                          ? 'Tidak ada customer'
                          : 'Customer tidak ditemukan untuk "${_searchCustomerController.text}"',
                      style: TextStyle(color: _textPrimary),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    if (_searchCustomerController.text.isNotEmpty)
                      Text(
                        'Pastikan ejaan benar atau coba nama lain',
                        style: TextStyle(color: _textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filteredCustomerList.length,
                itemBuilder: (context, index) {
                  final customer = _filteredCustomerList[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: _backgroundColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.person, color: _primaryColor, size: 18),
                      ),
                      title: Text(customer.cusNama ?? '',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      subtitle: Text('Kode: ${customer.cusKode}',
                          style: TextStyle(fontSize: 12, color: _textSecondary)),
                      trailing: _selectedCustomerCode == customer.cusKode
                          ? Icon(Icons.check_circle, color: _successColor)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _customerController.text = customer.cusNama ?? '';
                          _selectedCustomerCode = customer.cusKode;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Tutup'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGroupPFDialog() {
    _searchGroupPFController.clear();
    setState(() {
      _filteredGroupPFList = _groupPFList;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
                  Icon(Icons.category, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'Pilih Group Produk',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _searchGroupPFController,
                  decoration: InputDecoration(
                    hintText: 'Cari Group Produk...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    prefixIcon: Icon(Icons.search, color: _primaryColor),
                  ),
                  onChanged: _searchGroupPF,
                ),
              ),
            ),
            Expanded(
              child: _isLoadingGroupPF
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: _primaryColor),
                    SizedBox(height: 12),
                    Text('Memuat data Group Produk...',
                        style: TextStyle(color: _textPrimary)),
                  ],
                ),
              )
                  : _filteredGroupPFList.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.category_outlined, size: 48, color: _textSecondary),
                    SizedBox(height: 12),
                    Text(
                      _searchGroupPFController.text.isEmpty
                          ? 'Tidak ada Group Produk'
                          : 'Group Produk tidak ditemukan',
                      style: TextStyle(color: _textPrimary),
                    ),
                    if (_searchGroupPFController.text.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: OutlinedButton(
                            onPressed: () {
                              _searchGroupPFController.clear();
                              _searchGroupPF('');
                            },
                            child: Text('Tampilkan semua'),
                          ),
                        ),
                      ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filteredGroupPFList.length,
                itemBuilder: (context, index) {
                  final groupPF = _filteredGroupPFList[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: _backgroundColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.category, color: Colors.orange, size: 18),
                      ),
                      title: Text(groupPF.namaGrouppf,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kode: ${groupPF.kodeGrouppf}',
                              style: TextStyle(fontSize: 12, color: _textSecondary)),
                          // Text('HNA: Rp ${NumberFormat('#,###').format(groupPF.hnaGrouppf)}',
                          //     style: TextStyle(fontSize: 11, color: _textSecondary)),
                        ],
                      ),
                      trailing: _selectedGroupPFCode == groupPF.kodeGrouppf
                          ? Icon(Icons.check_circle, color: _successColor)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _groupPFController.text = groupPF.namaGrouppf;
                          _selectedGroupPFCode = groupPF.kodeGrouppf;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Tutup'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // void _showGroupPFDialog() {
  //   _searchGroupPFController.clear();
  //   _searchGroupPF('');
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) => Container(
  //       height: MediaQuery.of(context).size.height * 0.8,
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.only(
  //           topLeft: Radius.circular(20),
  //           topRight: Radius.circular(20),
  //         ),
  //       ),
  //       child: Column(
  //         children: [
  //           Container(
  //             padding: EdgeInsets.all(16),
  //             decoration: BoxDecoration(
  //               gradient: LinearGradient(
  //                 colors: [_primaryColor, _accentColor],
  //                 begin: Alignment.topLeft,
  //                 end: Alignment.bottomRight,
  //               ),
  //               borderRadius: BorderRadius.only(
  //                 topLeft: Radius.circular(20),
  //                 topRight: Radius.circular(20),
  //               ),
  //             ),
  //             child: Row(
  //               children: [
  //                 Icon(Icons.category, color: Colors.white),
  //                 SizedBox(width: 12),
  //                 Text(
  //                   'Pilih Group Produk',
  //                   style: TextStyle(
  //                     color: Colors.white,
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 16,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Padding(
  //             padding: EdgeInsets.all(16),
  //             child: Container(
  //               height: 40,
  //               decoration: BoxDecoration(
  //                 color: _backgroundColor,
  //                 borderRadius: BorderRadius.circular(10),
  //                 border: Border.all(color: Colors.grey.shade300),
  //               ),
  //               child: TextField(
  //                 controller: _searchGroupPFController,
  //                 decoration: InputDecoration(
  //                   hintText: 'Cari Group Produk...',
  //                   border: InputBorder.none,
  //                   contentPadding: EdgeInsets.symmetric(horizontal: 12),
  //                   prefixIcon: Icon(Icons.search, color: _primaryColor),
  //                 ),
  //                 onChanged: (value) => _searchGroupPF(value),
  //               ),
  //             ),
  //           ),
  //           Expanded(
  //             child: _isLoadingGroupPF
  //                 ? Center(child: CircularProgressIndicator(color: _primaryColor))
  //                 : _groupPFList.isEmpty
  //                 ? Center(
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Icon(Icons.category_outlined, size: 48, color: _textSecondary),
  //                   SizedBox(height: 12),
  //                   Text(
  //                     _searchGroupPFController.text.isEmpty
  //                         ? 'Tidak ada Group Produk'
  //                         : 'Group Produk tidak ditemukan',
  //                     style: TextStyle(color: _textPrimary),
  //                   ),
  //                 ],
  //               ),
  //             )
  //                 : ListView.builder(
  //               padding: EdgeInsets.symmetric(horizontal: 16),
  //               itemCount: _groupPFList.length,
  //               itemBuilder: (context, index) {
  //                 final groupPF = _groupPFList[index];
  //                 return Container(
  //                   margin: EdgeInsets.only(bottom: 8),
  //                   decoration: BoxDecoration(
  //                     color: _backgroundColor,
  //                     borderRadius: BorderRadius.circular(10),
  //                   ),
  //                   child: ListTile(
  //                     leading: Container(
  //                       width: 36,
  //                       height: 36,
  //                       decoration: BoxDecoration(
  //                         color: Colors.orange.withOpacity(0.1),
  //                         borderRadius: BorderRadius.circular(8),
  //                       ),
  //                       child: Icon(Icons.category, color: Colors.orange, size: 18),
  //                     ),
  //                     title: Text(groupPF.namaGrouppf,
  //                         style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
  //                     subtitle: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text('Kode: ${groupPF.kodeGrouppf}',
  //                             style: TextStyle(fontSize: 12, color: _textSecondary)),
  //                         Text('HNA: Rp ${NumberFormat('#,###').format(groupPF.hnaGrouppf)}',
  //                             style: TextStyle(fontSize: 11, color: _textSecondary)),
  //                       ],
  //                     ),
  //                     trailing: _selectedGroupPFCode == groupPF.kodeGrouppf
  //                         ? Icon(Icons.check_circle, color: _successColor)
  //                         : null,
  //                     onTap: () {
  //                       Navigator.pop(context);
  //                       setState(() {
  //                         _groupPFController.text = groupPF.namaGrouppf;
  //                         _selectedGroupPFCode = groupPF.kodeGrouppf;
  //                       });
  //                     },
  //                   ),
  //                 );
  //               },
  //             ),
  //           ),
  //           Container(
  //             padding: EdgeInsets.all(16),
  //             child: SizedBox(
  //               width: double.infinity,
  //               child: OutlinedButton(
  //                 onPressed: () => Navigator.pop(context),
  //                 child: Text('Tutup'),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Future<void> _saveProject() async {
    if (_nomorController.text.isEmpty) {
      _showSnackBar('Nomor project belum digenerate', _warningColor);
      return;
    }

    if (_selectedCustomerCode == null) {
      _showSnackBar('Harap pilih customer', _warningColor);
      return;
    }

    if (_selectedGroupPFCode == null) {
      _showSnackBar('Harap pilih Group Produk', _warningColor);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final generatedNumber = await _generateProjectNumber();
    if (generatedNumber == null) {
      throw Exception('Gagal generate nomor project');
    }

    try {
      final generatedNumber = await _generateProjectNumber();
      if (generatedNumber == null) {
        throw Exception('Gagal generate nomor project');
      }

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/add'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "pj_nomor": generatedNumber,
          "pj_tanggal": _tanggalController.text,
          "pj_user": widget.user ?? '',
          "pj_cus_kode": _selectedCustomerCode!,
          "pj_kd_grouppf": _selectedGroupPFCode!.toString(),
        },
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _nomorController.text = generatedNumber;
          });

          _showSnackBar('Project berhasil disimpan!', _successColor);
          widget.onProjectSaved();

          await Future.delayed(Duration(seconds: 1));
          Navigator.pop(context);
        } else {
          _showSnackBar('Gagal menyimpan: ${result['message']}', _errorColor);
        }
      } else {
        _showSnackBar('Gagal terhubung ke server', _errorColor);
      }
    } catch (e) {
      _showSnackBar('Error: $e', _errorColor);
    } finally {
      setState(() {
        _isLoading = false;
      });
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

  Future<void> _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final oldDate = _tanggalController.text;
      final newDate = DateFormat('yyyy-MM-dd').format(picked);

      setState(() {
        _tanggalController.text = newDate;
      });

      if (oldDate != newDate) {
        await _reloadGroupPFBasedOnDate();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          _buildFixedHeader(),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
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
                        _buildFormField(
                          label: 'Nomor Project',
                          value: _nomorController.text,
                          icon: Icons.numbers,
                          isLoading: _isGeneratingNumber,
                          onTap: _generateProjectNumber,
                          showRefresh: true,
                        ),

                        SizedBox(height: 16),

                        _buildFormField(
                          label: 'Tanggal',
                          value: _tanggalController.text,
                          icon: Icons.calendar_today,
                          onTap: _showDatePicker,
                        ),

                        SizedBox(height: 16),

                        _buildFormField(
                          label: 'Customer',
                          value: _customerController.text,
                          icon: Icons.person,
                          hintText: 'Pilih customer...',
                          onTap: _showCustomerDialog,
                          isRequired: true,
                        ),

                        SizedBox(height: 16),

                        _buildFormField(
                          label: 'Group Produk',
                          value: _groupPFController.text,
                          icon: Icons.category,
                          hintText: 'Pilih Group Produk...',
                          onTap: _showGroupPFDialog,
                          isRequired: true,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveProject,
                      icon: _isLoading
                          ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Icon(Icons.save, size: 20),
                      label: Text(
                        'SIMPAN PROJECT',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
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
              child: Icon(Icons.add_box, color: Colors.white, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tambah Project",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Buat project baru",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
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

  Widget _buildFormField({
    required String label,
    required String value,
    required IconData icon,
    String? hintText,
    bool isLoading = false,
    bool showRefresh = false,
    bool isRequired = false,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _errorColor,
                ),
              ),
          ],
        ),
        SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 48,
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: value.isEmpty && isRequired ? _errorColor.withOpacity(0.3) : Colors.grey.shade300,
                width: value.isEmpty && isRequired ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: value.isEmpty ? _textSecondary : _primaryColor,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: isLoading
                      ? Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _primaryColor,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Generating...',
                        style: TextStyle(
                          fontSize: 13,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  )
                      : Text(
                    value.isNotEmpty ? value : (hintText ?? ''),
                    style: TextStyle(
                      fontSize: 13,
                      color: value.isNotEmpty ? _textPrimary : _textSecondary,
                    ),
                  ),
                ),
                // if (showRefresh && !isLoading)
                  // IconButton(
                  //   icon: Icon(Icons.refresh, size: 18, color: _primaryColor),
                  //   onPressed: onTap,
                  //   padding: EdgeInsets.zero,
                  //   constraints: BoxConstraints(minWidth: 30),
                  // )
                // else
                  if (!isLoading)
                  Icon(Icons.arrow_drop_down, size: 20, color: _primaryColor),
              ],
            ),
          ),
        ),
      ],
    );
  }
}