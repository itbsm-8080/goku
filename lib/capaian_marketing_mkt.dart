import 'package:flutter/material.dart';
import 'package:goku/models/capaian_marketing_mkt_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';

class CapaianMarketingByMkt extends StatefulWidget {
  CapaianMarketingByMkt(
      {super.key, this.periode, this.tahun, this.mkt_kode, this.mkt_nama});
  String? periode;
  String? tahun;
  String? mkt_kode;
  String? mkt_nama;

  @override
  State<CapaianMarketingByMkt> createState() => _CapaianMarketingByMktState();
}

class _CapaianMarketingByMktState extends State<CapaianMarketingByMkt> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController mkt_nama = TextEditingController();
  bool isLoading = false;
  List _listCapaianMarketingbyMkt = [];
  TextEditingController editingController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    mkt_nama = TextEditingController(text: widget.mkt_nama);
    _ambilDataMarketing();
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

  _ambilDataMarketing() async {
    setState(() {
      isLoading = true;
    });
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/pencapaian_marketing/mkt'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "periode": widget.periode,
          "tahun": widget.tahun,
          "mkt_kode": widget.mkt_kode
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allCM = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCapaianMarketingbyMkt> capaianMarketingModels = [];
    allCM.forEach((element) {
      capaianMarketingModels.add(DataCapaianMarketingbyMkt(
          target: element['Target'] == null ? 0 : element['Target'],
          realisasi: element['Realisasi'],
          namaGrouppf: element['nama_grouppf'],
          qtyCapai: element['Qty_Capai'],
          qtyTarget: element['Qty_target'],
          presentase: element['presentase']));
    });

    setState(() {
      isLoading = false;
      _listCapaianMarketingbyMkt = capaianMarketingModels;
    });
  }

  _cariDataMarketing(cari) async {
    setState(() {
      isLoading = true;
    });
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/pencapaian_marketing/mkt/cari'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "periode": widget.periode,
          "tahun": widget.tahun,
          "mkt_kode": widget.mkt_kode,
          "nama_grouppf": cari
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allCM = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCapaianMarketingbyMkt> capaianMarketingModels = [];
    allCM.forEach((element) {
      capaianMarketingModels.add(DataCapaianMarketingbyMkt(
          target: element['Target'] == null ? 0 : element['Target'],
          realisasi: element['Realisasi'],
          namaGrouppf: element['nama_grouppf'],
          qtyCapai: element['Qty_Capai'],
          qtyTarget: element['Qty_target'],
          presentase: element['presentase']));
    });

    setState(() {
      isLoading = false;
      _listCapaianMarketingbyMkt = capaianMarketingModels;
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
          Row(
            children: [
              Flexible(
                  child: Padding(
                padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: TextField(
                    controller: editingController,
                    cursorColor: Color(0xff4b260c),
                    onChanged: (value) {
                      _cariDataMarketing(editingController.text);
                    },
                    decoration: InputDecoration(
                      labelText: 'Cari',
                      suffixIcon: Icon(Icons.search),
                      suffixIconColor: Color(0xff4b260c),
                    )),
              )),
            ],
          ),
          isLoading
              ? Padding(
                  padding: EdgeInsets.only(top: 150),
                  child: Center(child: CircularProgressIndicator()))
              : _listCapaianMarketingbyMkt.isEmpty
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
                          // shrinkWrap: true,
                          // scrollDirection: Axis.vertical,
                          itemCount: _listCapaianMarketingbyMkt.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataCapaianMarketingbyMkt marketing =
                                _listCapaianMarketingbyMkt[index];

                            return ListTile(
                              onTap: () {},
                              title: Text(
                                marketing.namaGrouppf,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Target : Rp. ${marketing.target == null ? 0 : formatAmount(marketing.target.toString())}")),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Realisasi : Rp. ${marketing.realisasi == null ? 0 : formatAmount(marketing.realisasi.toString())}")),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Persentase : ${marketing.presentase == null ? 0 : marketing.presentase.toStringAsFixed(2)} %")),
                                ],
                              ),
                              trailing: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "QTY : ${marketing.qtyTarget == null ? 0 : formatAmount(marketing.qtyTarget.toString())}")),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "QTY : ${marketing.qtyCapai == null ? 0 : formatAmount(marketing.qtyCapai.toString())}")),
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
                "Capian Marketing",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Text(
                "Nama",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TextField(
                    readOnly: true,
                    controller: mkt_nama,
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
