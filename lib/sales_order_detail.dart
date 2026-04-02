import 'dart:convert';
import 'package:goku/form/form_barang.dart';
import 'package:goku/sales_order.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:goku/models/so_dtl_models.dart';
import 'package:goku/models/stock_models.dart';
import 'package:http/http.dart' as http;
import 'package:convert/convert.dart';
import 'config/app_config.dart';

class SalesOrderDetail extends StatefulWidget {
  SalesOrderDetail({super.key, this.dbase, this.sod_so_nomor, this.cus_nama, this.so_tanggal, this.nama, this.sls_kode});
  String? sod_so_nomor;
  String? dbase;
  String? so_tanggal;
  String? cus_nama;
  String? sls_kode;
  String? nama;

  @override
  State<SalesOrderDetail> createState() => _SalesOrderDetailState();
}

class _SalesOrderDetailState extends State<SalesOrderDetail> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController so_nomor = TextEditingController();
  TextEditingController nama_customer = TextEditingController();
  TextEditingController nama_barang= TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  TextEditingController _sod_qty = TextEditingController();

  List _listSalesOrderDetail = [];
  List _listbuatSearch = [];
  List _listDataBarang = [];

  bool isLoading = false;

  String? _selectedBarang;
  String? _selectedBarangSatuan;

  @override
  void initState() {

    so_nomor = TextEditingController(text: widget.sod_so_nomor);
    nama_customer = TextEditingController(text: widget.cus_nama);

    // TODO: implement initState
    _ambilBarang();
    _ambilSODtl();
    super.initState();
  }

    _setStatusKirim() async{
      final response = await http.post(
      Uri.parse("${AppConfig.baseUrl}/so/hdr/setkirim"
      ),
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body:
          { "dbase" : widget.dbase, "so_nomor" : widget.sod_so_nomor});
    }

    Future _formTambah() async {
    var result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FormBarang(dbase: widget.dbase, sod_so_nomor: widget.sod_so_nomor, so_tanggal: widget.so_tanggal, cus_nama: widget.cus_nama, sls_kode: widget.sls_kode, nama: widget.nama,)),
              );
 
      await _ambilSODtl();

  }

  Future _formUbah(DataSoDtl barang) async {
    var result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FormBarang(dbase: widget.dbase, sod_so_nomor: widget.sod_so_nomor, barang: barang,)),
              );

    
      await _ambilSODtl();
    
  }




  _hapusBarang(sod_so_nomor, sod_brg_kode, position) async {
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/so/dtl/delete"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "sod_so_nomor" : sod_so_nomor,
          "sod_brg_kode" : sod_brg_kode.toString()
         });
    
    final output = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
              'Berhasil hapus Data Barang'),
        ));
    setState(() {
      _listSalesOrderDetail.removeAt(position);
    });      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Gagal hapus Data Barang'),
        ));
      
    }
  }


  _ambilSODtl() async {
      var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/so/dtl'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "dbase" : widget.dbase, "so_nomor": widget.sod_so_nomor}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allSODtl =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSoDtl> soDtlModels = [];
    allSODtl.forEach((element) {
      soDtlModels.add(DataSoDtl(
        sodSoNomor: element['sod_so_nomor'],
        sodBrgKode: element['sod_brg_kode'],
        sodBrgSatuan:  element['sod_brg_satuan'],
        sodQty: element['sod_qty'],
        brgNama: element['brg_nama']
          ));
    }
    );

    setState(() {
      _listbuatSearch = allSODtl;
      _listSalesOrderDetail = soDtlModels;
    });

  }

 

  _ambilBarang() async {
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
        { "dbase" : widget.dbase }).timeout(Duration(seconds: 60));
    if (response.statusCode != 200) {
      return [];
    }
    print(response.body);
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
    
    if (!mounted) return;

    setState(() {
      isLoading = true;
      _listDataBarang = dataStockModels;
    });
  }

  _cariBarang(brg_nama) async {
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
        { "dbase" : widget.dbase, "brg_nama" : brg_nama});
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
      isLoading = false;
      _listDataBarang = dataStockModels;
    });
  }

    Future<bool> _onWillPop() async {
    return (await
      Navigator.push(context,
                    MaterialPageRoute(builder: (context) => SalesOrder(dbase: widget.dbase, sls_kode: widget.sls_kode, nama: widget.nama,))
      )
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return 
    WillPopScope(
    onWillPop: _onWillPop,  
    child:
    Scaffold(
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: (){
          DateTime _tanggal = DateFormat('yyyy-MM-dd').parse(widget.so_tanggal!);
          String _tanggal_final = DateFormat('yyyy-MM-dd').format(_tanggal).toString();
          DateTime _tgl = DateTime.now();
          String _tanggal_saat_ini = DateFormat('yyyy-MM-dd').format(_tgl).toString();
          

          if (_tanggal_final == _tanggal_saat_ini){
              final aksi = 'Tambah';
              _formTambah();
              // _showDialog(aksi,null,null,null, null, widget.sod_so_nomor);
          } else {
            AlertDialog peringatan = AlertDialog(
                                title: Text("Perhatian"),
                                content: Container(
                                  height: 100,
                                  child: Column(
                                    children: [
                                      Text(
                                        "Tidak Bisa Menambah Nama Barang"
                                      )
                                    ],
                                  ),
                                ),
                                
                                actions: [
                                  TextButton(
                                    onPressed: (){
                                      // _peringatanRencana(rencana.mkId, index);
                                      Navigator.pop(context);
                                    },
                                    child: Text("Oke")
                                  )
                                ],
                              );
                              showDialog(context: context, builder: (context) => peringatan);
          }

          

          


        },
      ),
      bottomNavigationBar:
      BottomAppBar( //bottom navigation bar on scaffold
        color:Colors.blue[800],
        shape: CircularNotchedRectangle(), //shape of notch
        notchMargin: 5, //notche margin between floating button and bottom appbar
        child: Row( //children inside bottom appbar
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(height: 50,),
            Padding(padding: EdgeInsets.only(right: 20,),
            child: ElevatedButton.icon(
              onPressed: () {
                _setStatusKirim();
                
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => SalesOrder(dbase: widget.dbase, sls_kode: widget.sls_kode, nama: widget.nama,))
                );
              },
              style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen
                        ),
              icon: Icon(Icons.save),
              label: Text("Simpan SO"),
            )),
            SizedBox(height: 50,),
          ]
        ),
      ),
    ));
  }

  void _showDialogBarang() {
    // flutter defined function
    showDialog(
      context: context,
      builder: (BuildContext context) {

        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          content: StatefulBuilder(  // You need this, notice the parameters below:
        builder: (BuildContext context, StateSetter setState) {
          return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 400.0, // Change as per your requirement
          width: 300.0, // Change as per your requirement
          child:
          Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child:
              TextField(

                controller: editingController,
                cursorColor: Color(0xff4b260c),
                onSubmitted: (value) {
                  // print(editingController.text);
                  setState(() {

                    _cariBarang(editingController.text);
                  });
                },
                decoration: InputDecoration(

                    labelText: 'Cari',
                    suffixIcon: Icon(Icons.search),
                    suffixIconColor: Color(0xff4b260c),

            ))),

            Expanded(child:
            ListView.builder(
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            itemCount: _listDataBarang.length,
            itemBuilder: (BuildContext context, int index) {
              DataStock stock = _listDataBarang[index];
              return
              ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        nama_barang.text = stock.brgNama!;
                        _selectedBarang = stock.brgKode.toString();
                        _selectedBarangSatuan = stock.brgSatuan;

                      });
                    },
                    title: Text(
                      '${stock.brgNama}'
                    ),
                    subtitle: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 8,
                          ),
                          child: Text("Kode : ${stock.brgKode}"),
                        ),
                      ],
                    ),

                  );
            },
          ) )
          ],)
        ),
      ],
    );

        }),
        );
      },
    );
  }

  // void _showDialog(aksi, brg_nama, brg_kode, brg_satuan, sod_qty, sod_so_nomor) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       nama_barang = TextEditingController(text: brg_nama == null ? '' : brg_nama);
  //       _sod_qty = TextEditingController(text: sod_qty == null ? '' : sod_qty.toString());
  //       if (aksi == "Ubah") {
          
  //           _selectedBarang = brg_kode.toString();
  //           _selectedBarangSatuan = brg_satuan;
        
  //       }
        



  //       return AlertDialog(
  //         contentPadding: EdgeInsets.all(10),
  //         title: aksi == "Tambah" ? Text("Tambah Barang", style: TextStyle(fontSize: 15),) : Text("Ubah Barang", style: TextStyle(fontSize: 15),),
  //         content: StatefulBuilder(  
  //       builder: (BuildContext context, StateSetter setState) {
  //         return Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Container(
  //               height: 250.0, 
  //               width: 300.0, 
  //               child: 
  //               Column(children: [
  //                 SizedBox(height: 20,),
  //                 Padding(padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
  //                   child:
  //                   TextField(
  //                     controller: nama_barang,
  //                     readOnly: true,
  //                     onTap: (() {
  //                       if (aksi == "Tambah") {
  //                       _showDialogBarang();

  //                       } else {
                        
  //                       AlertDialog peringatan = AlertDialog(
  //                               title: Text("Perhatian"),
  //                               content: Container(
  //                                 height: 100,
  //                                 child: Column(
  //                                   children: [
  //                                     Text(
  //                                       "Tidak Bisa Mengubah Nama Barang"
  //                                     )
  //                                   ],
  //                                 ),
  //                               ),
                                
  //                               actions: [
  //                                 TextButton(
  //                                   onPressed: (){
  //                                     // _peringatanRencana(rencana.mkId, index);
  //                                     Navigator.pop(context);
  //                                   },
  //                                   child: Text("Oke")
  //                                 )
  //                               ],
  //                             );
  //                             showDialog(context: context, builder: (context) => peringatan);
  //                       }
                        
  //                     }),
  //                     decoration: InputDecoration(
  //                     labelText: 'Pilih Barang',
  //                     border: OutlineInputBorder(
  //                       borderRadius: BorderRadius.circular(15),
  //                     ),
  //                       filled: true,
  //                       fillColor: Colors.white
                      

  //                     ),
  //                   )
  //                 ),
  //                 Padding(padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
  //                   child:
  //                   TextField(
  //                     controller: _sod_qty,
  //                     keyboardType: TextInputType.number,
  //                     decoration: InputDecoration(
  //                     labelText: 'Jumlah Barang',
  //                     border: OutlineInputBorder(
  //                       borderRadius: BorderRadius.circular(15),
  //                     ),
  //                       filled: true,
  //                       fillColor: Colors.white
                      

  //                     ),
  //                   )
  //                 ),
                  
  //                 Padding(padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
  //                   child: 
  //                   ElevatedButton(
  //                     onPressed: () {
  //                       _validasiInput(aksi, sod_so_nomor, nama_barang.text, _selectedBarang, _selectedBarangSatuan,_sod_qty.text);
  //                     },
  //                     child: aksi == 'Tambah' ? Text("Tambah Data") : Text("Ubah Data"),
  //                     )
  //                 )

                  
                
  //               ],)
  //             ),
  //           ],
  //         );
  //       }),
  //       );
  //     },
  //   );  
  // }

  Widget _buildBody(BuildContext context) {
    return
    Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          _listSalesOrderDetail.isEmpty ?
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
            itemCount: _listSalesOrderDetail.length,
            itemBuilder: (BuildContext context, int index) {
              DataSoDtl so_dtl = _listSalesOrderDetail[index];
              DateTime tanggal = DateFormat('yyyy-MM-dd').parse(widget.so_tanggal!);
              String tanggal_final = DateFormat('yyyy-MM-dd').format(tanggal).toString();
              DateTime tgl = DateTime.now();
              String tanggal_saat_ini = DateFormat('yyyy-MM-dd').format(tgl).toString();

              return
              ListTile(



                onTap: () {
                  

                },
                trailing:
                tanggal_final == tanggal_saat_ini ?
                  FittedBox(
                      fit: BoxFit.fill,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              final aksi = 'Ubah';
                              // _showDialog(aksi, so_dtl.brgNama, so_dtl.sodBrgKode, so_dtl.sodBrgSatuan, so_dtl.sodQty, so_dtl.sodSoNomor);
                              _formUbah(so_dtl);
                            },
                            icon: Icon(Icons.edit)
                          ),
                          // button hapus
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: (){
                              //membuat dialog konfirmasi hapus
                              AlertDialog hapus = AlertDialog(
                                title: Text("Perhatian"),
                                content: Container(
                                  height: 100,
                                  child: Column(
                                    children: [
                                      Text(
                                        "Yakin ingin Menghapus Data ${so_dtl.brgNama}"
                                      )
                                    ],
                                  ),
                                ),
                                //terdapat 2 button.
                                //jika ya maka jalankan _deleteKontak() dan tutup dialog
                                //jika tidak maka tutup dialog
                                actions: [
                                  TextButton(
                                    onPressed: (){
                                      _hapusBarang(so_dtl.sodSoNomor, so_dtl.sodBrgKode, index);
                                      Navigator.pop(context);
                                    },
                                    child: Text("Ya")
                                  ),
                                  TextButton(
                                    child: Text('Tidak'),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              );
                              showDialog(context: context, builder: (context) => hapus);
                            },
                          ),
                          
                        ],
                      ),
                    )
                :
                  FittedBox(
                      fit: BoxFit.fill,
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove_red_eye_rounded),
                            onPressed: (){
                              //membuat dialog konfirmasi hapus
                              AlertDialog hapus = AlertDialog(
                                title: Text("Informasi"),
                                content: Container(
                                  height: 100, 
                                  child: Column(
                                    children: [
                                      Text(
                                        "Maaf anda hanya diperkenankan untuk mengubah atau menghapus data hari ini"
                                      )
                                    ],
                                  ),
                                ),
                                //terdapat 2 button.
                                //jika ya maka jalankan _deleteKontak() dan tutup dialog
                                //jika tidak maka tutup dialog
                                actions: [
                                  TextButton(
                                    onPressed: (){
                                      Navigator.pop(context);
                                    }, 
                                    child: Text("Ya")
                                  ), 
                                ],
                              );
                              showDialog(context: context, builder: (context) => hapus);

                            }, 
                          )
                        ],
                      ),
                    ),
                title: Text(so_dtl.brgNama, style: TextStyle(fontWeight: FontWeight.bold),),
                subtitle: Text("Jumlah : ${so_dtl.sodQty}"),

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
      padding: const EdgeInsets.fromLTRB(0, 50.0, 0, 15.0),
      decoration: BoxDecoration(
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container( height: 166, width: MediaQuery.of(context).size.width,
          child: Column(

            children: [
              Text(
              "Detail Sales Order",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: so_nomor,
              decoration: InputDecoration(

                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),
            )
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 5, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: nama_customer,
              decoration: InputDecoration(

                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),
            )
            ),




          ]),)
        ],
      ),
    );
  }
}