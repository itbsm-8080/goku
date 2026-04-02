import 'package:flutter/material.dart';
import 'package:goku/history_jual_fp.dart';
import 'package:goku/models/history_jual_customer_models.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'config/app_config.dart';

class HistoryJualCustomer extends StatefulWidget {
  HistoryJualCustomer(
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
  State<HistoryJualCustomer> createState() => _HistoryJualCustomerState();
}

class _HistoryJualCustomerState extends State<HistoryJualCustomer> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController cus_nama = TextEditingController();
  bool isLoading = false;
  List _listHistoryJualByCustomer = [];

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
    cus_nama = TextEditingController(text: widget.cus_nama);
    initializeDateFormatting();

    // TODO: implement initState
    super.initState();
  }

  _ambilDataHistoryJual() async {
    setState(() {
      isLoading = true;
    });
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/history_jual/customer'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "cus_nama": widget.cus_nama,
          "sls_nama": widget.salesman,
          "dbase": widget.dbase,
          "tgl_awal": widget.tgl_awal,
          "tgl_akhir": widget.tgl_akhir
        });
    if (response.statusCode != 200) {
      return [];
    }
    print(jsonDecode(response.body));

    List allHistoryJual =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryCustomer> historyJualModels = [];
    allHistoryJual.forEach((element) {
      historyJualModels.add(DataHistoryCustomer(
          tanggal: element['tanggal'],
          faktur: element['faktur'],
          total: element['Total']));
    });

    setState(() {
      isLoading = false;
      _listHistoryJualByCustomer = historyJualModels;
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
              : _listHistoryJualByCustomer.isEmpty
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
                          itemCount: _listHistoryJualByCustomer.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataHistoryCustomer history =
                                _listHistoryJualByCustomer[index];
                            DateTime tanggal =
                                DateFormat('yyyy-MM-dd').parse(history.tanggal);
                            String tanggal_final = DateFormat('yyyy-MM-dd')
                                .format(tanggal)
                                .toString();
                            tanggal_final = DateFormat.yMMMMEEEEd('id')
                                .format(DateTime.parse(tanggal_final));

                            return Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: ListTile(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => HistoryJualFP(
                                                  dbase: widget.dbase,
                                                  fpd_fp_nomor: history.faktur,
                                                  total: history.total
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
                                                          HistoryJualFP(
                                                            dbase: widget.dbase,
                                                            fpd_fp_nomor:
                                                                history.faktur,
                                                            total: history.total
                                                                .toInt()
                                                                .toString(),
                                                          )));
                                            },
                                            icon: Icon(Icons
                                                .arrow_forward_ios_rounded)),
                                      ],
                                    ),
                                  ),
                                  title: Text(
                                    history.faktur,
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(top: 5),
                                        child:
                                            Text("Tanggal : ${tanggal_final}"),
                                      ),
                                      Padding(
                                          padding: EdgeInsets.only(top: 5),
                                          child: Text(
                                              "Total : Rp. ${formatAmount(history.total.toInt().toString())}",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold)))
                                    ],
                                  ),
                                ));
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
