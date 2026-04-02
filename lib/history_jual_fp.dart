import 'package:flutter/material.dart';
import 'package:goku/models/history_jual_fp_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';

class HistoryJualFP extends StatefulWidget {
  HistoryJualFP({super.key, this.dbase, this.fpd_fp_nomor, this.total});
  String? dbase;
  String? total;
  String? fpd_fp_nomor;

  @override
  State<HistoryJualFP> createState() => _HistoryJualFPState();
}

class _HistoryJualFPState extends State<HistoryJualFP> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController fp_nomor = TextEditingController();
  bool isLoading = false;
  List _listHistoryJualByFP = [];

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
    _ambilDataHistoryJual();
    fp_nomor = TextEditingController(text: widget.fpd_fp_nomor);

    // TODO: implement initState
    super.initState();
  }

  _ambilDataHistoryJual() async {
    setState(() {
      isLoading = true;
    });
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/history_jual/fp'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "dbase": widget.dbase,
          "fpd_fp_nomor": widget.fpd_fp_nomor,
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allHistoryJual =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryFp> historyJualModels = [];
    allHistoryJual.forEach((element) {
      historyJualModels.add(DataHistoryFp(
          nama: element['Nama'],
          qty: element['Qty'],
          harga: element['harga'],
          disc: element['disc']));
    });

    setState(() {
      isLoading = false;
      _listHistoryJualByFP = historyJualModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  "Total Rp ${formatAmount(widget.total)}",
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
              : _listHistoryJualByFP.isEmpty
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
                          itemCount: _listHistoryJualByFP.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataHistoryFp history = _listHistoryJualByFP[index];

                            return ListTile(
                              title: Text(
                                history.nama,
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
                                      child: Text(
                                          "Harga : Rp. ${formatAmount(history.harga.toInt().toString())}",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold))),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Disc : ${history.disc.toInt().toString()} %",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold)))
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
                "Faktur",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TextField(
                    readOnly: true,
                    controller: fp_nomor,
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
