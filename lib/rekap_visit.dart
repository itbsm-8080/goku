import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:goku/dashboard.dart';
import 'package:goku/detail_visit.dart';
import 'package:goku/detail_visit_gambar.dart';
import 'package:goku/form/kirim_catatan_visit.dart';
import 'package:goku/models/foto_models.dart';
import 'package:goku/models/rekap_visit_mgr_models.dart';
import 'package:goku/models/rekap_visit_models.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'package:deep_pick/deep_pick.dart';
import 'package:goku/rekap_visit_mgr.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' show cos, sqrt, asin;
import 'config/app_config.dart';

class RekapVisit extends StatefulWidget {
  const RekapVisit({super.key, this.nama, this.dbase, this.tanggal_dari_mgr});
  final String? nama;
  final String? tanggal_dari_mgr;
  final String? dbase;

  @override
  State<RekapVisit> createState() => _RekapVisitState();
}

class _RekapVisitState extends State<RekapVisit> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController tanggal = TextEditingController();
  TextEditingController nama_sales = TextEditingController();

  String? _foto;
  String? _total_jarak = '0';
  int? _status;

  List _listCabang = [];
  List _listHistoryRekap = [];
  List _prosesDataRekap = [];

  String? _selectedCabang;

  double calculateDistance(lat1, lon1, lat2, lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 -
        c((lat2 - lat1) * p) / 2 +
        c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  _ambilData() async {
    final prefs = await SharedPreferences.getInstance();

    final int? status = prefs.getInt("status");
    print(widget.dbase);
    print(widget.nama);
    // DateTime tanggal = DateTime.now();
    // String tanggal_final = DateFormat('yyyy-MM-dd').format(tanggal).toString();
    // print(tanggal_final);
    if ((widget.tanggal_dari_mgr == null) || (widget.tanggal_dari_mgr == '')) {
      DateTime tgl = DateTime.now();
      String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
      final response = await http
          .post(Uri.parse("${AppConfig.baseUrl}/rekapsales"), headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      }, body: {
        "dbase": widget.dbase,
        "user": widget.nama,
        "tanggal": tanggal_final
      });
      if (response.statusCode != 200) {
        return [];
      }
      List allHistoryRekap =
          (jsonDecode(response.body) as Map<String, dynamic>)['data'];
      List<DataHistoryRekap> historyRekapModels = [];
      allHistoryRekap.forEach((element) {
        historyRekapModels.add(DataHistoryRekap(
            id: element['id'],
            customer: element['customer'],
            cusNama: element['cus_nama'],
            tanggal: element['tanggal'],
            latitude: element['latitude'],
            longitude: element['longitude'],
            catatan: element['catatan'],
            statusKirim: element["status_kirim"],
            jarak: element["jarak"]

            // foto: element['foto']['data']
            ));
      });
      int totalDistance = 0;
      for (var i = 0; i < allHistoryRekap.length; i++) {
        totalDistance +=
            int.tryParse(allHistoryRekap[i]["jarak"].toString()) ?? 0;
      }
      final total_jarak = totalDistance / 1000;

      setState(() {
        _prosesDataRekap = allHistoryRekap;
        _listHistoryRekap = historyRekapModels;
        _total_jarak = total_jarak.toString();
      });
    } else {
      String tanggal_final = widget.tanggal_dari_mgr!;
      final response = await http
          .post(Uri.parse("${AppConfig.baseUrl}/rekapsales"), headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      }, body: {
        "dbase": widget.dbase,
        "user": widget.nama,
        "tanggal": tanggal_final
      });
      if (response.statusCode != 200) {
        return [];
      }
      List allHistoryRekap =
          (jsonDecode(response.body) as Map<String, dynamic>)['data'];
      List<DataHistoryRekap> historyRekapModels = [];
      allHistoryRekap.forEach((element) {
        historyRekapModels.add(DataHistoryRekap(
            id: element['id'],
            customer: element['customer'],
            cusNama: element['cus_nama'],
            tanggal: element['tanggal'],
            latitude: element['latitude'],
            longitude: element['longitude'],
            catatan: element['catatan'],
            statusKirim: element["status_kirim"],
            jarak: element["jarak"]

            // foto: element['foto']['data']
            ));
      });
      int totalDistance = 0;
      for (var i = 0; i < allHistoryRekap.length; i++) {
        totalDistance +=
            int.tryParse(allHistoryRekap[i]["jarak"].toString()) ?? 0;
      }
      final total_jarak = totalDistance / 1000;

      setState(() {
        _prosesDataRekap = allHistoryRekap;
        _listHistoryRekap = historyRekapModels;
        _total_jarak = total_jarak.toString();
        _status = status;
      });
    }
  }

  _cariData(tanggal) async {
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/rekapsales"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "user": widget.nama,
      "tanggal": tanggal
    });
    if (response.statusCode != 200) {
      return [];
    }
    List allHistoryRekap =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryRekap> historyRekapModels = [];
    allHistoryRekap.forEach((element) {
      historyRekapModels.add(DataHistoryRekap(
          id: element['id'],
          customer: element['customer'],
          cusNama: element['cus_nama'],
          tanggal: element['tanggal'],
          latitude: element['latitude'],
          longitude: element['longitude'],
          catatan: element['catatan'],
          statusKirim: element["status_kirim"],
          jarak: element["jarak"]

          // foto: element['foto']['data']
          ));
    });
    int totalDistance = 0;
    for (var i = 0; i < allHistoryRekap.length; i++) {
      totalDistance +=
          int.tryParse(allHistoryRekap[i]["jarak"].toString()) ?? 0;
    }
    final total_jarak = totalDistance / 1000;

    setState(() {
      _prosesDataRekap = allHistoryRekap;
      _listHistoryRekap = historyRekapModels;
      _total_jarak = total_jarak.toString();
    });
  }

  @override
  void initState() {
    initializeDateFormatting();
    if ((widget.tanggal_dari_mgr == null) || (widget.tanggal_dari_mgr == '')) {
      DateTime tgl = DateTime.now();
      String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
      tanggal = TextEditingController(text: tanggal_final);
    } else {
      tanggal = TextEditingController(text: widget.tanggal_dari_mgr);
    }

    nama_sales = TextEditingController(text: widget.nama);
    // TODO: implement initState
    _ambilData();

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

  Future<bool> _onWillPop1() async {
    return (await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RekapVisitMgr(),
            ))) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _status == 1
            ? _onWillPop1
            : _status == 99
                ? _onWillPop1
                : _onWillPop,
        child: Scaffold(
          body: _buildBody(context),
          bottomNavigationBar: BottomAppBar(
            //bottom navigation bar on scaffold
            color: Colors.blue[800],
            shape: CircularNotchedRectangle(), //shape of notch
            notchMargin:
                5, //notche margin between floating button and bottom appbar
            child: Row(
                //children inside bottom appbar
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    height: 50,
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      right: 20,
                    ),
                    child: Text(
                      "Total jarak tempuh $_total_jarak km",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 50,
                  ),
                ]),
          ),
          floatingActionButton: _getFAB(),
        ));
  }

  Widget _getFAB() {
    if (_listHistoryRekap.isEmpty) {
      return Container();
    } else {
      return FloatingActionButton.extended(
          backgroundColor: Colors.green,
          icon: Icon(Icons.send),
          label: Text("Kirim Data"),
          onPressed: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => KirimCatatanVisit(
                          rekap: _prosesDataRekap,
                          nama: widget.nama,
                        )));
          });
    }
  }

  //

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          _listHistoryRekap.isEmpty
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
                      itemCount: _listHistoryRekap.length,
                      itemBuilder: (BuildContext context, int index) {
                        DataHistoryRekap rekap = _listHistoryRekap[index];
                        String tanggalStr = rekap.tanggal;
                        DateTime visitDate;

                        try {
                          // Coba parse langsung (untuk format ISO)
                          visitDate = DateTime.parse(tanggalStr);
                        } catch (e) {
                          try {
                            // Jika gagal, coba format custom
                            visitDate = DateFormat('yyyy-MM-dd HH:mm:ss').parse(tanggalStr);
                          } catch (e2) {
                            // Fallback ke DateTime.now() jika masih gagal
                            visitDate = DateTime.now();
                            print('Gagal parse tanggal: $tanggalStr');
                          }
                        }

                        visitDate = visitDate.toLocal();

                        String tanggal_second = DateFormat('HH:mm:ss').format(visitDate);
                        String tanggal_final = DateFormat.yMMMMEEEEd('id').format(visitDate);

                        return ListTile(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => DetailVisit(
                                          id: rekap.id,
                                          customer: rekap.cusNama,
                                          dbase: widget.dbase,
                                          nama: widget.nama,
                                          tanggal_dari_mgr:
                                              widget.tanggal_dari_mgr,
                                        )));
                          },
                          title: Text(rekap.customer),
                          subtitle: Text('${tanggal_second} ${tanggal_final}'),
                        );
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
            height: 166,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Rekap Visit",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TextField(
                    readOnly: true,
                    controller: nama_sales,
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white),
                  )),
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
                          _cariData(tanggal.text);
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
