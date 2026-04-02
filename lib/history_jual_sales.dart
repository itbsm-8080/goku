import 'package:flutter/material.dart';
import 'package:goku/history_jual_customer.dart';
import 'package:goku/history_jual_marketing.dart';
import 'package:goku/models/history_jual_sales.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config/app_config.dart';

class HistoryJualSales extends StatefulWidget {
  HistoryJualSales(
      {super.key,
      this.tgl_awal,
      this.tgl_akhir,
      this.dbase,
      this.salesman,
      this.total});
  String? tgl_awal;
  String? tgl_akhir;
  String? dbase;
  String? salesman;
  String? total;

  @override
  State<HistoryJualSales> createState() => _HistoryJualSalesState();
}

class _HistoryJualSalesState extends State<HistoryJualSales> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController sls_nama = TextEditingController();
  bool isLoading = false;
  List _listHistoryJualBySls = [];
  String? _jabatan;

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
    sls_nama = TextEditingController(text: widget.salesman);

    // TODO: implement initState
    super.initState();
  }

  _ambilDataHistoryJual() async {
    setState(() {
      isLoading = true;
    });
    final prefs = await SharedPreferences.getInstance();
    final String? kar_jabatan = prefs.getString("jabatan");
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/history_jual/sales'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "sls_nama": widget.salesman,
          "dbase": widget.dbase,
          "tgl_awal": widget.tgl_awal,
          "tgl_akhir": widget.tgl_akhir
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allHistoryJual =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryJualSales> historyJualModels = [];
    allHistoryJual.forEach((element) {
      historyJualModels.add(DataHistoryJualSales(
          cusNama: element['cus_nama'], total: element['Total']));
    });

    setState(() {
      _jabatan = kar_jabatan;
      isLoading = false;
      _listHistoryJualBySls = historyJualModels;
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
              : _listHistoryJualBySls.isEmpty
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
                          itemCount: _listHistoryJualBySls.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataHistoryJualSales history =
                                _listHistoryJualBySls[index];

                            return ListTile(
                              onTap: () {
                                if (_jabatan == 'Marketing') {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              HistoryJualMarketing(
                                                dbase: widget.dbase,
                                                tgl_awal: widget.tgl_awal,
                                                tgl_akhir: widget.tgl_akhir,
                                                salesman: widget.salesman,
                                                cus_nama: history.cusNama,
                                                total: history.total
                                                    .toInt()
                                                    .toString(),
                                              )));
                                } else {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              HistoryJualCustomer(
                                                dbase: widget.dbase,
                                                tgl_awal: widget.tgl_awal,
                                                tgl_akhir: widget.tgl_akhir,
                                                salesman: widget.salesman,
                                                cus_nama: history.cusNama,
                                                total: history.total
                                                    .toInt()
                                                    .toString(),
                                              )));
                                }
                              },
                              trailing: FittedBox(
                                fit: BoxFit.fill,
                                child: Row(
                                  children: [
                                    // button hapus
                                    IconButton(
                                        onPressed: () {
                                          if (_jabatan == 'Marketing') {
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        HistoryJualMarketing(
                                                          dbase: widget.dbase,
                                                          tgl_awal:
                                                              widget.tgl_awal,
                                                          tgl_akhir:
                                                              widget.tgl_akhir,
                                                          salesman:
                                                              widget.salesman,
                                                          cus_nama:
                                                              history.cusNama,
                                                          total: history.total
                                                              .toInt()
                                                              .toString(),
                                                        )));
                                          } else {
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        HistoryJualCustomer(
                                                          dbase: widget.dbase,
                                                          tgl_awal:
                                                              widget.tgl_awal,
                                                          tgl_akhir:
                                                              widget.tgl_akhir,
                                                          salesman:
                                                              widget.salesman,
                                                          cus_nama:
                                                              history.cusNama,
                                                          total: history.total
                                                              .toInt()
                                                              .toString(),
                                                        )));
                                          }
                                        },
                                        icon: Icon(
                                            Icons.arrow_forward_ios_rounded)),
                                  ],
                                ),
                              ),
                              title: Text(
                                history.cusNama,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                  "Nilai : Rp. ${formatAmount(history.total.toInt().toString())}",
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
            height: 125,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "History Jual",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Text(
                "Sales",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TextField(
                    readOnly: true,
                    controller: sls_nama,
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
