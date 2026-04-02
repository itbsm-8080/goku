import 'dart:convert';

import 'package:deep_pick/deep_pick.dart';
import 'package:flutter/material.dart';
import 'package:goku/dashboard.dart';
import 'package:goku/form/form_customer.dart';
import 'package:goku/models/so_customer_models.dart';
import 'package:goku/models/so_hdr_models.dart';
import 'package:goku/sales_order_detail.dart';
import 'package:http/http.dart' as http;
import 'package:convert/convert.dart';
import 'package:goku/models/customer_model.dart';
import 'package:intl/intl.dart';
import 'config/app_config.dart';

class SalesOrder extends StatefulWidget {
  SalesOrder({super.key, this.dbase, this.nama, this.sls_kode});
  String? dbase;
  String? nama;
  String? sls_kode;

  @override
  State<SalesOrder> createState() => _SalesOrderState();
}

class _SalesOrderState extends State<SalesOrder> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController nama_sales = TextEditingController();
  TextEditingController tanggal = TextEditingController();
  TextEditingController _cus_nama = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  String? _selectedCustomer;
  List _listCustomer = [];
  bool isLoading = false;


  List _listSalesOrder = [];


  @override
  void initState() {
    nama_sales = TextEditingController(text: widget.nama);
    DateTime tgl = DateTime.now();
    String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
    tanggal = TextEditingController(text: tanggal_final);
    // TODO: implement initState
    super.initState();
    _ambilSO();
  }

  _ambilSO() async {
    print(widget.dbase);
    print(widget.sls_kode);
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/so/hdr'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "dbase" : widget.dbase, "sls_kode" : widget.sls_kode}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allSOHdr =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSoHdr> soHdrModels = [];
    allSOHdr.forEach((element) {
      soHdrModels.add(DataSoHdr(
        soNomor: element['so_nomor'],
        soTanggal: element['so_tanggal'],
        cusNama:  element['cus_nama'],
        soCusKode: element['soCusKode'],
        soStatuskirim: element['so_statuskirim'],
        soStatuseksekusi: element['so_statuseksekusi']
          ));
    }
    );

    setState(() {
      _listSalesOrder = soHdrModels;
    });
  }

  _hapusSO(so_nomor, position) async {
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/so/hdr/delete"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "so_nomor" : so_nomor,
         });
    
    final output = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
              'Berhasil hapus Data Sales Order'),
        ));
    setState(() {
      _listSalesOrder.removeAt(position);
    });      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Gagal hapus Sales Order'),
        ));
      
    }
  }

  _cariSO(tanggal) async {
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/so/hdr/cari'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "dbase" : widget.dbase, "sls_kode" : widget.sls_kode, "so_tanggal" : tanggal}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allSOHdr =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSoHdr> soHdrModels = [];
    allSOHdr.forEach((element) {
      soHdrModels.add(DataSoHdr(
        soNomor: element['so_nomor'],
        soTanggal: element['so_tanggal'],
        cusNama:  element['cus_nama'],
        soCusKode: element['soCusKode'],
        soStatuskirim: element['so_statuskirim'],
        soStatuseksekusi: element['so_statuseksekusi']
          ));
    }
    );

    setState(() {
      _listSalesOrder = soHdrModels;
    });

  }

  Future<bool> _onWillPop() async {
    return (await
      Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (context) => Dashboard(), ), (route) => false)
      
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
          final aksi = "Tambah";
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => FormCustomer(dbase: widget.dbase, sls_kode: widget.sls_kode,nama: widget.nama,)),
          ); 
        },
      ),
    ));
  }

  Widget _buildBody(BuildContext context) {
    return
    Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          _listSalesOrder.isEmpty ?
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
            itemCount: _listSalesOrder.length,
            itemBuilder: (BuildContext context, int index) {
              DataSoHdr so = _listSalesOrder[index];
              print("====DEBUG");
              print(so.soTanggal);
              DateTime tanggal = DateFormat('yyyy-MM-dd').parse(so.soTanggal);
              print(tanggal);
              String tanggal_final = DateFormat('yyyy-MM-dd').format(tanggal).toString();
              DateTime tgl = DateTime.now();
              String tanggal_saat_ini = DateFormat('yyyy-MM-dd').format(tgl).toString();

              return
              ListTile(



                onTap: () {
                  // Navigator.push(context,
                  //   MaterialPageRoute(builder: (context) => RencanaKunjunganDetail(nama: widget.nama, dbase: widget.dbase, cabang: widget.cabang, mk_id: rencana.mkId.toString(), mk_nama: rencana.mkNama,))
                  // );

                },
                trailing:
                tanggal_final == tanggal_saat_ini ?
                  FittedBox(
                      fit: BoxFit.fill,
                      child: Row(
                        children: [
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
                                        "Yakin ingin Menghapus Data Sales Order ${so.soNomor}"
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
                                      _hapusSO(so.soNomor, index);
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
                          IconButton(
                            onPressed: () {
                              Navigator.push(context,
                                MaterialPageRoute(builder: (context) => SalesOrderDetail(cus_nama: so.cusNama, dbase: widget.dbase, sod_so_nomor: so.soNomor,so_tanggal: so.soTanggal, nama: widget.nama, sls_kode: widget.sls_kode,))
                              );
                            },
                            icon: Icon(Icons.remove_red_eye_rounded)
                          ),
                        ],
                      ),
                    )
                :
                FittedBox(
                      fit: BoxFit.fill,
                      child: Row(
                        children: [
                          // button hapus
                          IconButton(
                            onPressed: () {
                              Navigator.push(context,
                                MaterialPageRoute(builder: (context) => SalesOrderDetail(cus_nama: so.cusNama, dbase: widget.dbase, sod_so_nomor: so.soNomor, so_tanggal: so.soTanggal,))
                              );
                            },
                            icon: Icon(Icons.remove_red_eye_rounded)
                          ),
                        ],
                      ),
                    ),

                title: Text(so.cusNama, style: TextStyle(fontWeight: FontWeight.bold),),
                subtitle: 
                 Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Padding(padding: EdgeInsets.only(top: 5),
                  child:
                  Text(so.soNomor, style: TextStyle(fontWeight: FontWeight.bold),),),
                  Padding(padding: EdgeInsets.only(top: 5),
                  child:
                  Row(children: [
                  Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.0),
                                  color: so.soStatuskirim == 1 ? Colors.green : Colors.red,
                                  ),
                                
                                
                                padding: EdgeInsets.all(5),
                                child: Text( so.soStatuskirim == 1 ? "Sudah Kirim" : "Belum Kirim", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                              ),
                              SizedBox(width: 10,),
                              Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.0),
                                  color: so.soStatuseksekusi == 1 ? Colors.green : Colors.red,
                                  ),
                                
                                
                                padding: EdgeInsets.all(5),
                                child: Text(so.soStatuseksekusi == 1 ? "Sudah Diproses" : "Belum Diproses", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                              ),
                              
                              
                              ])
                              ),
                ],),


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
              "Sales Order",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: nama_sales,
              decoration: InputDecoration(

                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),
            )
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
                      controller: tanggal,
                        decoration: InputDecoration( 
                          
                          suffixIcon: Icon(Icons.calendar_today, color: Colors.blue,), 
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),
                        
                        readOnly: true,  
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            
                              context: context, initialDate: DateTime.now(),
                              firstDate: DateTime(2000), 
                              lastDate: DateTime(2101)
                          );
                          
                          if(pickedDate != null ){
                              String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate); 
                                
                              setState(() {
                                tanggal.text = formattedDate;
                              });
                          }else{
                              print("Date is not selected");
                          }
                        },
                    )
                    )
                  ),
                
                Flexible(
                  child: 
                  Padding(padding: EdgeInsets.fromLTRB(50, 10, 20, 0),
                    child: SizedBox(width: 100 ,child:  ElevatedButton( 
                      onPressed: () {
                        _cariSO(tanggal.text);
                      
                    }, child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen[500]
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