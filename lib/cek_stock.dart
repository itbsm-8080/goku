import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:goku/models/stock_models.dart';
import 'package:goku/models/unit_models.dart';
import 'package:http/http.dart' as http;
import 'package:convert/convert.dart';
import 'config/app_config.dart';

class CekStock extends StatefulWidget {
  const CekStock({super.key});

  @override
  State<CekStock> createState() => _CekStockState();
}

class _CekStockState extends State<CekStock> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController cari = TextEditingController();
  String? _selectedCabang;
  String? _dbase;
  bool isLoading = false;

  List _listDataBarang = [];
  List _listCabang = [];

  @override
  void initState() {
    _ambilCabang();
    super.initState();
  }

  _validasiStock(cabang, brg_nama , dbase) async {
    if ((cabang == null) || (brg_nama == '')){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Mohon lengkapi data Cabang!'),
          ));

    } else {
      _cariStock(brg_nama, dbase);
    }
  }

  _cariStock(brg_nama, dbase) async {
    setState(() {
      isLoading = true;
    });
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/stock/cek"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "dbase" : dbase, "brg_nama" : brg_nama}).timeout(Duration(seconds: 60));
    if (response.statusCode != 200) {
      return [];
    }
    List allDataStock =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataStock> dataStockModels = [];
    allDataStock.forEach((element) {
      dataStockModels.add(DataStock(
        brgKode: element['brg_kode'],
        brgNama: element['brg_nama'],
        brgSatuan: element['brg_satuan'],
        stockBarang: element['stock_barang']
      ));
    }
    );

    setState(() {
      _listDataBarang = dataStockModels;
      isLoading = false;
    });
  }

  _ambilCabang() async {
    var response =
        await http.get(Uri.parse('${AppConfig.baseUrl}/cabang'));
    if (response.statusCode != 200) {
      return [];
    }

    List cabangModels =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];

    setState(() {
      _listCabang = cabangModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return
    Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),

          isLoading ?
          Padding(padding: EdgeInsets.only(top: 200), child:Center(child: CircularProgressIndicator())):
          _listDataBarang.isEmpty ?
          Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 100,),
                Text('Kosong'),
                ]))
          :
          Expanded(child: ListView.builder(
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            itemCount: _listDataBarang.length,
            itemBuilder: (BuildContext context, int index) {
              DataStock stock = _listDataBarang[index];


              return
              ListTile(
                leading: Icon(Icons.production_quantity_limits),
                title: Text(stock.brgNama),
                subtitle:  Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 8,
                          ),
                          child: Text("Kode : ${stock.brgKode}"),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 8,
                          ),
                          child: Text("Stock : ${stock.stockBarang}"),
                        ),
                      ],
                    ),
                // subtitle: Text('Stock: ${stock.stockBarang}', style: TextStyle(fontWeight: FontWeight.bold),),
                );

            }
            )
          )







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
          Container( height: 167, width: MediaQuery.of(context).size.width,
          child: Column(

            children: [
            Text(
              "Cek Stock",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            DropdownButtonFormField2(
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
                      .map((item) =>
                      DropdownMenuItem<String>(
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
                  final a = _listCabang.where((element) => element['cabang'] == value).toList();
                  _dbase = a.elementAt(0)['dbase'];

                });
              },
            ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [

                Flexible(
                  child:
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                    child:
                    TextField(
                        controller: cari,
                        decoration: InputDecoration(

                          suffixIcon: Icon(Icons.search, color: Colors.blue[800],),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),


                    )
                    )
                  ),

                Flexible(
                  child:
                  Padding(padding: EdgeInsets.fromLTRB(30, 10, 20, 0),
                    child: SizedBox(width: 100 ,child:  ElevatedButton(
                      onPressed: () {

                        _validasiStock(_selectedCabang, cari.text, _dbase);


                    }, child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen
                        ),
                    ),
                  ),)

                )
              ],
            ),


          ]),)

        ],
      ),
    );
  }

}