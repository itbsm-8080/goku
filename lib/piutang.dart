import 'package:flutter/material.dart';
import 'package:goku/models/piutang_cabang_models.dart';
import 'package:goku/piutang_sls.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config/app_config.dart';

class Piutang extends StatefulWidget {
  Piutang({super.key, this.dbase});
  String? dbase;

  @override
  State<Piutang> createState() => _PiutangState();
}

class _PiutangState extends State<Piutang> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController tgl_jatuh_tempo = TextEditingController();
  bool isLoading = false;
  List _listPiutang = [];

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

  @override
  void initState() {
    // TODO: implement initState
    DateTime now = DateTime.now();
    String tanggal_hr_ini = DateFormat('yyyy-MM-dd').format(now).toString();
    tgl_jatuh_tempo = TextEditingController(text: tanggal_hr_ini);
    _ambilDataPiutang();
    super.initState();
  }

  _ambilDataPiutang() async {
    setState(() {
      isLoading = true;
    });
    var response = await http
        .post(Uri.parse('${AppConfig.baseUrl}/piutang'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "tgl_jth_tempo": tgl_jatuh_tempo.text,
      "dbase": widget.dbase
    });
    if (response.statusCode != 200) {
      return [];
    }

    List allPiutang =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataPiutangCabang> piutangModels = [];
    allPiutang.forEach((element) {
      piutangModels.add(DataPiutangCabang(
          slsNama: element['sls_nama'], total: element['Total']));
    });

    setState(() {
      isLoading = false;
      _listPiutang = piutangModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          isLoading
              ? Padding(
                  padding: EdgeInsets.only(top: 200),
                  child: Center(child: CircularProgressIndicator()))
              : _listPiutang.isEmpty
                  ? Container(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                          SizedBox(
                            height: 200,
                          ),
                          Text('Kosong'),
                        ]))
                  : Expanded(
                      child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          itemCount: _listPiutang.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataPiutangCabang utang = _listPiutang[index];

                            return ListTile(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => PiutangSls(
                                              dbase: widget.dbase,
                                              sls_nama: utang.slsNama,
                                              tgl_jatuh_tempo:
                                                  tgl_jatuh_tempo.text,
                                              total: utang.total
                                                  .toInt()
                                                  .toString(),
                                            )));
                              },
                              trailing: FittedBox(
                                fit: BoxFit.fill,
                                child: Row(
                                  children: [
                                    // button hapus
                                    IconButton(
                                        onPressed: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      PiutangSls(
                                                        dbase: widget.dbase,
                                                        sls_nama: utang.slsNama,
                                                        tgl_jatuh_tempo:
                                                            tgl_jatuh_tempo
                                                                .text,
                                                        total: utang.total
                                                            .toInt()
                                                            .toString(),
                                                      )));
                                        },
                                        icon: Icon(
                                            Icons.arrow_forward_ios_rounded)),
                                  ],
                                ),
                              ),
                              title: Text(
                                utang.slsNama,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                  "Nilai : Rp. ${formatAmount(utang.total.toInt().toString())}",
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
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
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 107,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Data Piutang",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                          child: TextField(
                            controller: tgl_jatuh_tempo,
                            decoration: InputDecoration(
                                suffixIcon: Icon(
                                  Icons.calendar_today,
                                  color: Colors.blue,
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
                                String formattedDate =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);

                                setState(() {
                                  tgl_jatuh_tempo.text = formattedDate;
                                });
                              } else {
                                print("Date is not selected");
                              }
                            },
                          ))),
                  Flexible(
                      child: Padding(
                    padding: EdgeInsets.fromLTRB(50, 10, 20, 0),
                    child: SizedBox(
                      width: 100,
                      child: ElevatedButton(
                        onPressed: () {
                          _ambilDataPiutang();
                        },
                        child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightGreen),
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
