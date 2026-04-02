import 'package:flutter/material.dart';
import 'package:goku/models/list_produk_nsm.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/app_config.dart';

class ListProdukNSM extends StatefulWidget {
  const ListProdukNSM({super.key});

  @override
  State<ListProdukNSM> createState() => _ListProdukNSMState();
}

class _ListProdukNSMState extends State<ListProdukNSM> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController cari = TextEditingController();
  bool isLoading = false;

  List _listDataProduk = [];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting();
    _ambilProduk();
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

  _validasiStock(brg_nama) async {
    if (brg_nama == '') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Mohon lengkapi data Cabang!'),
      ));
    } else {
      _cariProduk(
        brg_nama,
      );
    }
  }

  _cariProduk(
    brg_nama,
  ) async {
    setState(() {
      isLoading = true;
    });
    final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/listproduk/cari"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "nama": brg_nama
        }).timeout(Duration(seconds: 60));
    if (response.statusCode != 200) {
      return [];
    }
    List allDataStock =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataListProduk> dataStockModels = [];
    allDataStock.forEach((element) {
      dataStockModels.add(DataListProduk(
          brgKode: element['brg_kode'],
          brgNama: element['brg_nama'],
          lastCost: element['LAST_COST'],
          tanggal: element['Tanggal']));
    });

    setState(() {
      _listDataProduk = dataStockModels;
      isLoading = false;
    });
  }

  _ambilProduk() async {
    setState(() {
      isLoading = true;
    });
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/listproduk"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }).timeout(Duration(seconds: 60));
    if (response.statusCode != 200) {
      return [];
    }
    List allDataStock =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataListProduk> dataStockModels = [];
    allDataStock.forEach((element) {
      dataStockModels.add(DataListProduk(
          brgKode: element['brg_kode'],
          brgNama: element['brg_nama'],
          lastCost: element['LAST_COST'],
          tanggal: element['Tanggal']));
    });

    setState(() {
      _listDataProduk = dataStockModels;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildBody(context));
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
              : _listDataProduk.isEmpty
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
                          itemCount: _listDataProduk.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataListProduk produk = _listDataProduk[index];

                            return ListTile(
                              leading: Icon(Icons.production_quantity_limits),
                              title: Text(produk.brgNama),
                              subtitle: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                    ),
                                    child: Text("Kode : ${produk.brgKode}"),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                    ),
                                    child: produk.tanggal == ''
                                        ? Text(
                                            "Taggal Beli  : ${produk.tanggal}")
                                        : Text(
                                            "Taggal Beli  : ${DateFormat.yMMMMEEEEd('id').format(DateTime.parse(DateFormat('yyyy-MM-dd').format(DateFormat('yyyy-MM-dd').parse(produk.tanggal)).toString()))}"),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                    ),
                                    child: Text(
                                        "Harga Beli : Rp. ${formatAmount(produk.lastCost.toString())}"),
                                  ),
                                ],
                              ),
                              // subtitle: Text('produk: ${produk.produkBarang}', style: TextStyle(fontWeight: FontWeight.bold),),
                            );
                          }))
        ],
      ),
    );
  }

  Container _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 50.0, 0, 15),
      decoration: BoxDecoration(
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 100,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Cek produk",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                          child: TextField(
                            controller: cari,
                            decoration: InputDecoration(
                                suffixIcon: Icon(
                                  Icons.search,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                filled: true,
                                fillColor: Colors.white),
                          ))),
                  Flexible(
                      child: Padding(
                    padding: EdgeInsets.fromLTRB(30, 10, 20, 0),
                    child: SizedBox(
                      width: 100,
                      child: ElevatedButton(
                        onPressed: () {
                          _validasiStock(
                            cari.text,
                          );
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
