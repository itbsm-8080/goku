import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:goku/dashboard.dart';
import 'package:goku/models/rekap_visit_mgr_models.dart';
import 'package:goku/rekap_visit.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'config/app_config.dart';

class RekapVisitMgr extends StatefulWidget {
  const RekapVisitMgr({super.key});

  @override
  State<RekapVisitMgr> createState() => _RekapVisitMgrState();
}

class _RekapVisitMgrState extends State<RekapVisitMgr> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController tanggal = TextEditingController();
  List _listCabang = [];
  List _listHistoryRekapMgr = [];

  String _dbase = '';
  String? _selectedCabang;

  _ambilDataCabang() async {
    var response =
        await http.get(Uri.parse('${AppConfig.baseUrl}/cabang'));
    if (response.statusCode != 200) {
      return [];
    }
    List allDataCabang =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];

    setState(() {
      _listCabang = allDataCabang;
    });
  }

  _validasiRekap(cabang, tanggal) async {
    if ((cabang == '') || (tanggal == '')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Mohon lengkapi data Cabang dan Tanggal !'),
      ));
    } else {
      _ambilDataRekap(cabang, tanggal);
    }
  }

  _ambilDataRekap(cabang, tanggal) async {
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/rekapvisit"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "cabang": cabang,
      "tanggal": tanggal
    });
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
    List allHistoryRekapMgr =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryRekapMgr> historyRekapMgrModels = [];
    allHistoryRekapMgr.forEach((element) {
      historyRekapMgrModels.add(DataHistoryRekapMgr(
          karNama: element['kar_nama'], kunjungan: element['kunjungan']));
    });

    setState(() {
      _listHistoryRekapMgr = historyRekapMgrModels;
    });
  }

  _ambilDB() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dbase = prefs.getString("dbase");
    print(dbase);
    setState(() {
      _dbase = dbase!;
    });
  }

  _simpanPilihanTerakhir(String cabang, String dbase) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_selected_cabang', cabang);
    await prefs.setString('last_selected_dbase', dbase);
    await prefs.setString('last_selected_tanggal', tanggal.text);
  }

  _loadPilihanTerakhir() async {
    DateTime tgl = DateTime.now();
    String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
    tanggal = TextEditingController(text: tanggal_final);
    final prefs = await SharedPreferences.getInstance();
    final String? lastCabang = prefs.getString('last_selected_cabang');
    final String? lastDbase = prefs.getString('last_selected_dbase');
    final String? lastTanggal = tanggal_final;

    if (lastCabang != null && lastDbase != null) {
      setState(() {
        _selectedCabang = lastCabang;
        _dbase = lastDbase;
        if (lastTanggal != null) {
          tanggal.text = lastTanggal;
        }
      });

      _ambilDataRekap(lastCabang, tanggal.text);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    _ambilDB();
    print(_dbase);
    DateTime tgl = DateTime.now();
    String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
    tanggal = TextEditingController(text: tanggal_final);
    _ambilDataCabang().then((_) {
      _loadPilihanTerakhir();
    });
    super.initState();
  }

  Future<bool> _onWillPop() async {
    return (await Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => Dashboard(),
            ),
            (route) => false)) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          body: _buildBody(context),
        ));
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          _listHistoryRekapMgr.isEmpty
              ? Container(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                      SizedBox(
                        height: 100,
                      ),
                      Text('Kosong'),
                    ]))
              : Expanded(
                  child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      itemCount: _listHistoryRekapMgr.length,
                      itemBuilder: (BuildContext context, int index) {
                        DataHistoryRekapMgr rekap = _listHistoryRekapMgr[index];
                        String nama = rekap.karNama;

                        return ListTile(
                            leading: Icon(Icons.person_pin),
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => RekapVisit(
                                            nama: nama,
                                            dbase: _dbase,
                                            tanggal_dari_mgr: tanggal.text,
                                          )));
                            },
                            trailing: Text(
                              '${rekap.kunjungan.toString()} Customer',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            title: Text(rekap.karNama));
                      }))
        ],
      ),
    );
  }

  Container _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 50.0, 0, 15.0),
      decoration: BoxDecoration(
        // borderRadius: BorderRadius.only(
        //   bottomLeft: Radius.circular(20.0),
        //   bottomRight: Radius.circular(20.0),
        // ),
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 167,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Rekap Visit",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: DropdownButtonFormField2(
                  // Tambahkan ini
                  value: _selectedCabang,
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

                      if (value != null && _dbase.isNotEmpty) {
                        _simpanPilihanTerakhir(value, _dbase);
                      }
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                          // child: SizedBox(
                          child: TextField(
                            controller: tanggal,
                            decoration: InputDecoration(
                                suffixIcon: Icon(
                                  Icons.calendar_today,
                                  color: Colors.blue[800],
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                filled: true,
                                fillColor: Colors.white),
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2101));

                              if (pickedDate != null) {
                                print(pickedDate);
                                String formattedDate =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                print(formattedDate);

                                setState(() {
                                  tanggal.text = formattedDate;
                                });
                              } else {
                                print("Date is not selected");
                              }
                            },
                          ))),
                  Flexible(
                      child: Padding(
                    padding: EdgeInsets.fromLTRB(30, 10, 20, 0),
                    child: SizedBox(
                      width: 100,
                      child: ElevatedButton(
                        onPressed: () {
                          _validasiRekap(_selectedCabang, tanggal.text);
                        },
                        child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightGreen[500]),
                      ),
                    ),
                  ))
                ],
              ),
            ]),
          )
        ],
      ),
    );
  }
}
