import 'package:flutter/material.dart';
import 'package:goku/form/form_barang.dart';
import 'package:goku/models/so_dtl_models.dart';
import 'package:goku/models/stock_models.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:convert/convert.dart';
import '../config/app_config.dart';

class FormPilihBarang extends StatefulWidget {
  FormPilihBarang({super.key, this.dbase,  this.sod_so_nomor, this.barang, this.cus_nama, this.so_tanggal, this.nama, this.sls_kode});
  String? dbase;
  String? sod_so_nomor;
  DataSoDtl? barang;
  String? so_tanggal;
  String? cus_nama;
  String? nama;
  String? sls_kode;



  @override
  State<FormPilihBarang> createState() => _FormPilihBarangState();
}

class _FormPilihBarangState extends State<FormPilihBarang> {
    final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController cari = TextEditingController();
  bool isLoading = false;

  List _listDataBarang = [];


    @override
  void initState() {
    // TODO: implement initState
   
    super.initState();
    // _ambilStock();

  }

    _validasiStock( brg_nama , dbase) async {
    if ( (brg_nama == '')){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Mohon lengkapi data Nama Barang'),
          ));

    } else {
      _cariStock(brg_nama, dbase);
    }
  }

  _ambilStock() async {
    setState(() {
      isLoading = true;
    });
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/stock"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "dbase" : widget.dbase,}).timeout(Duration(seconds: 60));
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
                title: Text(stock.brgNama!),
                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => FormBarang(dbase: widget.dbase, sod_so_nomor: widget.sod_so_nomor, barang: widget.barang, selectedBarang: stock.brgKode.toString(), nama_barang: stock.brgNama, satuan_barang: stock.brgSatuan, so_tanggal: widget.so_tanggal,cus_nama:widget.cus_nama, nama: widget.nama, sls_kode: widget.sls_kode,))
                  );
                },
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
        color: Colors.blue,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container( height: 107, width: MediaQuery.of(context).size.width,
          child: Column(
            
            children: [
            Text(
              "Pilih Barang",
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
                  child:
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                    child:
                    TextField(
                        controller: cari,
                        decoration: InputDecoration( 
                          
                          suffixIcon: Icon(Icons.search, color: Colors.blue,), 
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

                        _validasiStock( cari.text, widget.dbase);

                      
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