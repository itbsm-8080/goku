import 'package:flutter/material.dart';
import 'package:goku/models/history_jual_mkt_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';

class HistoryJualMarketing extends StatefulWidget {
  HistoryJualMarketing(
      {super.key,
      this.tgl_awal,
      this.tgl_akhir,
      this.dbase,
      this.salesman,
      this.total,
      this.cus_nama});
  String? tgl_awal;
  String? tgl_akhir;
  String? dbase;
  String? salesman;
  String? cus_nama;
  String? total;

  @override
  State<HistoryJualMarketing> createState() => _HistoryJualMarketingState();
}

class _HistoryJualMarketingState extends State<HistoryJualMarketing> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController cus_nama = TextEditingController();
  bool isLoading = false;
  List _listHistoryJualMkt = [];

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
    cus_nama = TextEditingController(text: widget.cus_nama);
    // TODO: implement initState
    super.initState();
    _ambilDataHistoryJual();
  }

  _ambilDataHistoryJual() async {
    setState(() {
      isLoading = true;
    });
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/history_jual/mkt'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "dbase": widget.dbase,
          "tgl_awal": widget.tgl_awal,
          "tgl_akhir": widget.tgl_akhir,
          "sls_nama": widget.salesman,
          "cus_nama": widget.cus_nama
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allHistoryJual =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryJualMkt> historyJualModels = [];
    allHistoryJual.forEach((element) {
      historyJualModels.add(DataHistoryJualMkt(
          brgNama: element['brg_nama'],
          brgKode: element['brg_kode'],
          qty: element['Qty']));
    });

    setState(() {
      isLoading = false;
      _listHistoryJualMkt = historyJualModels;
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
                  padding: EdgeInsets.only(top: 150),
                  child: Center(child: CircularProgressIndicator()))
              : _listHistoryJualMkt.isEmpty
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
                          itemCount: _listHistoryJualMkt.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataHistoryJualMkt history =
                                _listHistoryJualMkt[index];

                            return ListTile(
                              title: Text(
                                history.brgNama,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 5),
                                    child: Text("Qty : ${history.qty}"),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 5),
                                    child: Text("Kode : ${history.brgKode}"),
                                  ),
                                ],
                              ),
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
            height: 125,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "History Jual",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Text(
                "Customer",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TextField(
                    readOnly: true,
                    controller: cus_nama,
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white),
                  )),
            ]),
          )
        ],
      ),
    );
  }
}
