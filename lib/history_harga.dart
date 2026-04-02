import 'package:flutter/material.dart';
import 'package:goku/models/capaian_sales_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'config/app_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:goku/models/customer_model.dart';
import 'package:goku/models/history_harga_model.dart';
import 'package:intl/intl.dart';

class HistoryHarga extends StatefulWidget {
  HistoryHarga({super.key, this.dbase});
  String? dbase;

  @override
  State<HistoryHarga> createState() => _HistoryHargaState();
}

class _HistoryHargaState extends State<HistoryHarga> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  final TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  TextEditingController _customer = TextEditingController();
  TextEditingController _cabangController = TextEditingController();
  TextEditingController _searchController = TextEditingController(); // Controller untuk search

  String? _selectedPeriode;
  String? _selectedTahun;
  bool isLoading = false;
  String? _selectedCabang;
  String? _dbase;
  int? _status;
  String? _prefsDbase;
  String? _total = '0';
  String? _target = '0';
  String? _persentase = '0';

  String? _selectedCustomer;

  List<HistoryHargaModel> _listHistoryHarga = [];
  List<HistoryHargaModel> _filteredHistoryHarga = []; // List untuk hasil filter
  List _listCabang = [];
  List _listCustomer = [];
  bool _isSearching = false; // Status sedang search atau tidak

  @override
  void initState() {
    _ambilCabang();
    _ambilCustomer();
    _getUserData();
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    textEditingController.dispose();
    editingController.dispose();
    _customer.dispose();
    _cabangController.dispose();
    super.dispose();
  }

  _getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _status = prefs.getInt("status");
      _prefsDbase = prefs.getString("dbase");
      _selectedCabang = prefs.getString("cabang");
      _cabangController.text = _selectedCabang ?? '';

      if (_status != 99) {
        _dbase = _prefsDbase;
      }

      // Reset customer dan ambil data customer sesuai cabang
      _resetCustomer();
      _ambilCustomer();
    });
  }

  void _resetCustomer() {
    setState(() {
      _customer.clear();
      _selectedCustomer = null;
      _listCustomer = []; // Reset list customer
      _listHistoryHarga = []; // Reset history juga
      _filteredHistoryHarga = []; // Reset filtered data
      _searchController.clear(); // Clear search
      _isSearching = false; // Reset status search
    });
  }

  _ambilCabang() async {
    var response =
    await http.get(Uri.parse('${AppConfig.baseUrl}/cabang'));
    if (response.statusCode != 200) {
      AlertDialog hapus = AlertDialog(
        title: Text("Perhatian"),
        content: Container(
          height: 100,
          child: Column(
            children: [Text("Koneksi Internet Cabang sedang bermasalah")],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Ok")),
        ],
      );
      showDialog(context: context, builder: (context) => hapus);
    }

    List cabangModels =
    (jsonDecode(response.body) as Map<String, dynamic>)['data'];

    setState(() {
      _listCabang = cabangModels;
    });
  }

  _ambilCustomer() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dbase = prefs.getString("dbase");
    String dbaseToUse;

    if (_status == 99) {
      if (_dbase == null || _dbase!.isEmpty) {
        setState(() {
          _listCustomer = [];
        });
        return;
      }
      dbaseToUse = _dbase!;
    } else {
      if (_prefsDbase == null || _prefsDbase!.isEmpty) {
        setState(() {
          _listCustomer = [];
        });
        return;
      }
      dbaseToUse = _prefsDbase!;
    }

    var response = await http
        .post(Uri.parse('${AppConfig.baseUrl}/customer'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": dbaseToUse  // PASTIKAN pakai dbase yang aktif
    });

    if (response.statusCode != 200) {
      setState(() {
        _listCustomer = [];
      });
      return;
    }

    List allCustomer =
    (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCustomer> customerModels = [];
    allCustomer.forEach((element) {
      customerModels.add(DataCustomer(
        cusKode: element['Cus_kode'],
        cusNama: element['Cus_nama'],
        cusAlamat: element['Cus_alamat'],
        cusKota: element['Cus_kota'],
        cusFax: element['Cus_fax'],
        cusTelp: element['Cus_telp'],
        cusCp: element['Cus_CP'],
        cusEmail: element['cus_email'],
        cusPiutang: element['Cus_piutang'],
        cusJcKode: element['cus_jc_kode'],
        cusTop: element['cus_top'],
        cusShipaddress: element['cus_shipaddress'],
        cusNpwp: element['cus_npwp'],
        cusNamanpwp: element['cus_namanpwp'],
        cusAlamatnpwp: element['cus_alamatnpwp'],
        cusKotanpwp: element['cus_kotanpwp'],
        dateCreate: element['date_create'],
        dateModified: element['date_modified'],
        userCreate: element['user_create'],
        userModified: element['user_modified'],
        cusCabang: element['cus_cabang'],
        cusGcKode: element['cus_gc_kode'],
        cusLocked: element['cus_locked'],
      ));
    });

    setState(() {
      _listCustomer = customerModels;
    });
  }

  String formatAmount(price) {
    String priceInText = "";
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

  _ambilHistoryHarga(customer, tahun) async {
    // Tentukan dbase yang akan digunakan
    String dbaseToUse = _status == 99 ? _dbase! : _prefsDbase!;

    if (dbaseToUse.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Database tidak tersedia'),
      ));
      return;
    }

    if (customer == null || customer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Pilih customer terlebih dahulu'),
      ));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/history_harga'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "customer": customer,
          "tahun": tahun,
          "dbase": dbaseToUse,
        },
      );

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal mengambil data history harga'),
        ));
        return;
      }

      List allData = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
      List<HistoryHargaModel> historyModels = [];

      allData.forEach((element) {
        historyModels.add(HistoryHargaModel.fromJson(element));
      });

      setState(() {
        _listHistoryHarga = historyModels;
        _filteredHistoryHarga = historyModels; // Inisialisasi filtered data
        isLoading = false;
        _isSearching = false; // Reset status search
        _searchController.clear(); // Clear search field
      });

    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'),
      ));
    }
  }

  // Method untuk filter data berdasarkan pencarian
  void _filterHistoryHarga(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;

      if (query.isEmpty) {
        _filteredHistoryHarga = _listHistoryHarga;
      } else {
        _filteredHistoryHarga = _listHistoryHarga.where((history) {
          final productName = history.brgNama.toLowerCase();
          final productCode = history.brgKode.toLowerCase();
          final searchLower = query.toLowerCase();

          return productName.contains(searchLower) ||
              productCode.contains(searchLower);
        }).toList();
      }
    });
  }

  _cariCustomer(cus_nama) async {
    // Tentukan dbase yang akan digunakan
    String dbaseToUse;

    if (_status == 99) {
      // Status 99: gunakan _dbase dari dropdown cabang
      if (_dbase == null || _dbase!.isEmpty) {
        setState(() {
          _listCustomer = [];
        });
        return;
      }
      dbaseToUse = _dbase!;
    } else {
      // Bukan status 99: gunakan _prefsDbase dari shared preferences
      if (_prefsDbase == null || _prefsDbase!.isEmpty) {
        setState(() {
          _listCustomer = [];
        });
        return;
      }
      dbaseToUse = _prefsDbase!;
    }

    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/customer/cari"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": dbaseToUse,  // Gunakan dbase yang sudah ditentukan
      "cus_nama": cus_nama
    });
    if (response.statusCode != 200) {
      return [];
    }

    List allCustomer =
    (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCustomer> customerModels = [];
    allCustomer.forEach((element) {
      customerModels.add(DataCustomer(
        cusKode: element['Cus_kode'],
        cusNama: element['Cus_nama'],
        cusAlamat: element['Cus_alamat'],
        cusKota: element['Cus_kota'],
        cusFax: element['Cus_fax'],
        cusTelp: element['Cus_telp'],
        cusCp: element['Cus_CP'],
        cusEmail: element['cus_email'],
        cusPiutang: element['Cus_piutang'],
        cusJcKode: element['cus_jc_kode'],
        cusTop: element['cus_top'],
        cusShipaddress: element['cus_shipaddress'],
        cusNpwp: element['cus_npwp'],
        cusNamanpwp: element['cus_namanpwp'],
        cusAlamatnpwp: element['cus_alamatnpwp'],
        cusKotanpwp: element['cus_kotanpwp'],
        dateCreate: element['date_create'],
        dateModified: element['date_modified'],
        userCreate: element['user_create'],
        userModified: element['user_modified'],
        cusCabang: element['cus_cabang'],
        cusGcKode: element['cus_gc_kode'],
        cusLocked: element['cus_locked'],
      ));
    });

    setState(() {
      _listCustomer = customerModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
      bottomNavigationBar: _listHistoryHarga.isNotEmpty
          ? Container(
        height: 50,
        color: Colors.blue[800],
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _isSearching
                  ? 'Hasil: ${_filteredHistoryHarga.length}/${_listHistoryHarga.length}'
                  : 'Total Data: ${_listHistoryHarga.length}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Customer: ${_customer.text}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      )
          : null, // Tidak tampilkan bottom bar jika tidak ada data
    );
  }

  void _showDialog() {
    // flutter defined function
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          // title: new Text("Daftar Barang"),
          // content: setupAlertDialoadContainer(context),
          content:
          StatefulBuilder(// You need this, notice the parameters below:
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  // return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                        height: 400.0, // Change as per your requirement
                        width: 300.0, // Change as per your requirement
                        child: Column(
                          children: [
                            Padding(
                                padding:
                                const EdgeInsets.symmetric(horizontal: 15.0),
                                child: TextField(
                                    controller: editingController,
                                    cursorColor: Color(0xff4b260c),
                                    onChanged: (value) {
                                      setState(() {
                                        _cariCustomer(editingController.text);
                                      });
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'Cari',
                                      suffixIcon: Icon(Icons.search),
                                      suffixIconColor: Color(0xff4b260c),
                                    ))),
                            Expanded(
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  scrollDirection: Axis.vertical,
                                  itemCount: _listCustomer.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    DataCustomer customer = _listCustomer[index];
                                    return ListTile(
                                      onTap: () {
                                        Navigator.pop(context);
                                        setState(() {
                                          _customer.text = customer.cusNama;
                                          _selectedCustomer = customer.cusKode;
                                        });
                                      },
                                      title: Text('${customer.cusNama}'),
                                      subtitle: Column(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            child: Text("Kode : ${customer.cusKode}"),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ))
                          ],
                        )),
                  ],
                );
              }),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        children: <Widget>[
          _buildHeader(),
          // Tambahkan search field jika ada data
          if (_listHistoryHarga.isNotEmpty) _buildSearchField(),
          isLoading
              ? Padding(
              padding: EdgeInsets.only(top: 150),
              child: Center(child: CircularProgressIndicator()))
              : _getHistoryList()
        ],
      ),
    );
  }

  // Widget untuk search field
  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari produk...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          filled: true,
          fillColor: Colors.grey[100],
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _filterHistoryHarga('');
            },
          )
              : null,
        ),
        onChanged: _filterHistoryHarga,
      ),
    );
  }

  // Widget untuk menampilkan list history
  Widget _getHistoryList() {
    final displayList = _isSearching ? _filteredHistoryHarga : _listHistoryHarga;

    if (displayList.isEmpty) {
      if (_isSearching) {
        return Expanded( // TAMBAHKAN EXPANDED di sini
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 100),
                Icon(Icons.search_off, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Produk tidak ditemukan',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Coba dengan kata kunci lain',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        return Expanded( // TAMBAHKAN EXPANDED di sini
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 100),
                Icon(Icons.history, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Tidak ada data history harga',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Pilih customer dan tahun lalu klik Cari',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    return Expanded( // PASTIKAN Expanded di sini juga
      child: ListView.builder(
        shrinkWrap: true,
        physics: AlwaysScrollableScrollPhysics(), // Tambahkan ini
        padding: EdgeInsets.zero, // Pastikan padding zero
        itemCount: displayList.length,
        itemBuilder: (BuildContext context, int index) {
          HistoryHargaModel history = displayList[index];
          return _buildHistoryItem(history);
        },
      ),
    );
  }

  Widget _buildHistoryItem(HistoryHargaModel history) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              history.brgNama,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Kode: ${history.brgKode}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Harga',
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Rp ${_formatCurrency(history.fpdHarga)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Diskon %',
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      '${history.fpdDiscpr}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanggal',
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      _formatDate(history.fpTanggal),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Container _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 50.0, 0, 15.0),
      decoration: BoxDecoration(
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 227,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "History Harga",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: _status == 99
                    ? DropdownButtonFormField2( // Hanya tampilkan dropdown jika status 99
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  isExpanded: true,
                  hint: const Text(
                    'Pilih Cabang',
                    style: TextStyle(fontSize: 14),
                  ),
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.blue,
                  ),
                  iconSize: 30,
                  buttonHeight: 60,
                  buttonPadding: const EdgeInsets.only(left: 20, right: 10),
                  dropdownDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  items: _listCabang
                      .map((item) => DropdownMenuItem<String>(
                    value: item['cabang'],
                    child: Text(
                      item['cabang'],
                      style: const TextStyle(
                        fontSize: 14,
                      ),
                    ),
                  ))
                      .toList(),
                  validator: (value) {
                    if (value == null) {
                      return 'Silahkan Pilih Cabang';
                    }
                  },
                  onChanged: (value) {
                    setState(() {
                      _selectedCabang = value;
                      final a = _listCabang
                          .where((element) => element['cabang'] == value)
                          .toList();
                      _dbase = a.elementAt(0)['dbase'];

                      _resetCustomer();
                      _ambilCustomer();
                    });
                  },
                )
                    :TextFormField(
                  controller: _cabangController, // Gunakan controller
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'Cabang',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                        // child: SizedBox(
                        child: GestureDetector(
                          child: TextFormField(
                            controller: _customer,
                            readOnly: true,
                            onTap: (() {
                              // Cek apakah dbase tersedia
                              String dbaseToUse = _status == 99 ? _dbase! : _prefsDbase!;

                              if (dbaseToUse.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(_status == 99 ? 'Pilih cabang terlebih dahulu' : 'Database tidak tersedia'),
                                ));
                                return;
                              }
                              _showDialog();
                            }),
                            validator: (value) {
                              if (value == null) {
                                return 'Silahkan pilih Customer';
                              }
                            },
                            // controller: in_brg_nama,
                            decoration: InputDecoration(
                              hintText: 'Pilih Customer',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              isDense: true,
                              // contentPadding: EdgeInsets.zero,
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                        ),
                      )),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 5, 20, 0),
                      // child: SizedBox(
                      child: DropdownButtonFormField2(
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        isExpanded: true,
                        hint: const Text(
                          'Pilih Tahun',
                          style: TextStyle(fontSize: 14),
                        ),
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.blue,
                        ),
                        iconSize: 30,
                        buttonHeight: 60,
                        buttonPadding:
                        const EdgeInsets.only(left: 20, right: 10),
                        dropdownDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        items: ThnItems,
                        onChanged: (value) {
                          setState(() {
                            _selectedTahun = value;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                        child: SizedBox(
                          width: 100,
                          child: ElevatedButton(
                            onPressed: () {
                              _ambilHistoryHarga(_selectedCustomer, _selectedTahun);
                            },
                            child: Text('Cari'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.lightGreen),
                          ),
                        ),
                      ))
                ],
              )
            ]),
          )
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> get PeriodeItems {
    List<DropdownMenuItem<String>> menuItems = [
      DropdownMenuItem(child: Text("Januari"), value: "1"),
      DropdownMenuItem(child: Text("Februari"), value: "2"),
      DropdownMenuItem(child: Text("Maret"), value: "3"),
      DropdownMenuItem(child: Text("April"), value: "4"),
      DropdownMenuItem(child: Text("Mei"), value: "5"),
      DropdownMenuItem(child: Text("Juni"), value: "6"),
      DropdownMenuItem(child: Text("Juli"), value: "7"),
      DropdownMenuItem(child: Text("Agustus"), value: "8"),
      DropdownMenuItem(child: Text("September"), value: "9"),
      DropdownMenuItem(child: Text("Oktober"), value: "10"),
      DropdownMenuItem(child: Text("November"), value: "11"),
      DropdownMenuItem(child: Text("Desember"), value: "12"),
    ];
    return menuItems;
  }

  List<DropdownMenuItem<String>> get ThnItems {
    int currentYear = DateTime.now().year;
    int startYear = 2000;

    return List.generate(
      (currentYear - startYear + 1),
          (index) {
        String year = (currentYear - index).toString();
        return DropdownMenuItem(
          value: year,
          child: Text(year),
        );
      },
    );
  }
}