import 'package:flutter/material.dart';
import 'package:goku/models/customer_model.dart';
import 'package:goku/models/rencana_kunjungan_detail_models.dart';
import 'package:goku/models/rencana_kunjungan_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';


class RencanaKunjunganDetail extends StatefulWidget {
  RencanaKunjunganDetail({super.key, this.dbase, this.nama, this.cabang, this.mk_id, this.mk_nama});
  String? dbase;
  String? cabang;
  String? nama;
  String? mk_id;
  String? mk_nama;

  @override
  State<RencanaKunjunganDetail> createState() => _RencanaKunjunganDetailState();
}

class _RencanaKunjunganDetailState extends State<RencanaKunjunganDetail> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController mk_nama = TextEditingController();
  TextEditingController _cus_nama = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  String? _selectedCustomer;
  List _listCustomer = [];
  List _listRenKunjunganDetail = [];

  @override
  void initState() {
    mk_nama = TextEditingController(text: widget.mk_nama);
    _ambilData();
    _ambilCustomer();
    super.initState();
  }

   _ambilCustomer() async {

    var response =
        await http.post(Uri.parse('${AppConfig.baseUrl}/customer'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: { "dbase" : widget.dbase}
        );
    if (response.statusCode != 200) {
      return [];
    }

    List allCustomer =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCustomer> customerModels = [];
    allCustomer.forEach((element) {
      customerModels.add(DataCustomer(
        cusKode:  element['Cus_kode'],
        cusNama:  element['Cus_nama'],
        cusAlamat:  element['Cus_alamat'],
        cusKota:  element['Cus_kota'],
        cusFax:  element['Cus_fax'],
        cusTelp:  element['Cus_telp'],
        cusCp:  element['Cus_CP'],
        cusEmail:  element['cus_email'],
        cusPiutang:  element['Cus_piutang'],
        cusJcKode:  element['cus_jc_kode'],
        cusTop:  element['cus_top'],
        cusShipaddress:  element['cus_shipaddress'],
        cusNpwp: element['cus_npwp'],
        cusNamanpwp:  element['cus_namanpwp'],
        cusAlamatnpwp:  element['cus_alamatnpwp'],
        cusKotanpwp:  element['cus_kotanpwp'],
        dateCreate:  element['date_create'],
        dateModified:  element['date_modified'],
        userCreate:  element['user_create'],
        userModified: element['user_modified'],
        cusCabang:  element['cus_cabang'],
        cusGcKode:  element['cus_gc_kode'],
        cusLocked: element['cus_locked'],
          ));
    }
    );

    setState(() {
      _listCustomer = customerModels;
    });
  }

  _cariCustomer(cus_nama) async {

    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/customer/cari"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "dbase" : widget.dbase, "cus_nama" : cus_nama});
    if (response.statusCode != 200) {
      return [];
    }

    List allCustomer =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCustomer> customerModels = [];
    allCustomer.forEach((element) {
      customerModels.add(DataCustomer(
        cusKode:  element['Cus_kode'],
        cusNama:  element['Cus_nama'],
        cusAlamat:  element['Cus_alamat'],
        cusKota:  element['Cus_kota'],
        cusFax:  element['Cus_fax'],
        cusTelp:  element['Cus_telp'],
        cusCp:  element['Cus_CP'],
        cusEmail:  element['cus_email'],
        cusPiutang:  element['Cus_piutang'],
        cusJcKode:  element['cus_jc_kode'],
        cusTop:  element['cus_top'],
        cusShipaddress:  element['cus_shipaddress'],
        cusNpwp: element['cus_npwp'],
        cusNamanpwp:  element['cus_namanpwp'],
        cusAlamatnpwp:  element['cus_alamatnpwp'],
        cusKotanpwp:  element['cus_kotanpwp'],
        dateCreate:  element['date_create'],
        dateModified:  element['date_modified'],
        userCreate:  element['user_create'],
        userModified: element['user_modified'],
        cusCabang:  element['cus_cabang'],
        cusGcKode:  element['cus_gc_kode'],
        cusLocked: element['cus_locked'],
          ));
    }
    );

    setState(() {
      _listCustomer = customerModels;
    });
  }

  _ambilData() async {
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/rencana_detail/id"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "mkd_mk_id" : widget.mk_id, "dbase" : widget.dbase });
    if (response.statusCode != 200) {
      return [];
    }
    List allDataRencanaKunjunganDetail =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataRencanaKunjunganDetail> dataRencanaKunjunganDetailModels = [];
    allDataRencanaKunjunganDetail.forEach((element) {
      dataRencanaKunjunganDetailModels.add(DataRencanaKunjunganDetail(
        id: element['id'],
        mkdMkId: element['mkd_mk_id'],
        mkdCusKode: element['mkd_cus_kode'],
        cusNama: element['Cus_nama']

        ));
    }
    );


    setState(() {
      _listRenKunjunganDetail = dataRencanaKunjunganDetailModels;

    });
  }


  _hapusRencana(id, position) async {

    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/rencana_detail/delete"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "id" : id.toString() });
    
    final output = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
              'Berhasil hapus Data Customer Kunjungan'),
        ));
    setState(() {
      _listRenKunjunganDetail.removeAt(position);
    });      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Gagal hapus Data Customer Kunjungan'),
        ));
      
    }

  }

    _validasiInput(aksi, mkd_mk_id, mkd_cus_kode, cus_nama, id) async{

    if ( cus_nama == '' ){
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Mohon Isi Nama Customer Kunjungan !'),
          ));
    }else {
      _tambahUbahData(aksi, mkd_mk_id, mkd_cus_kode, id);
    }

  }

  _tambahUbahData(aksi, mkd_mk_id, mkd_cus_kode, id) async {
    if (aksi == 'Ubah') {
      final response = await http.post(
      Uri.parse("${AppConfig.baseUrl}/rencana_detail/edit"
      ),
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body:
          {
            "id": id.toString(),
            "mkd_mk_id": mkd_mk_id.toString(),
            "mkd_cus_kode": mkd_cus_kode,
      });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Colors.green,
            content: Text(
                'Berhasil Ubah Data Customer Kunjungan'),
          ));
          await _ambilData();
          Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Colors.red,
            content: Text(
                'Gagal Ubah Data Customer Kunjungan'),
          ));
        Navigator.pop(context);
        
      }

    } else {
      final response = await http.post(
      Uri.parse("${AppConfig.baseUrl}/rencana_detail/add"
      ),
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body:
          {
            "mkd_mk_id": mkd_mk_id,
            "mkd_cus_kode": mkd_cus_kode,
      });
      if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                  'Berhasil Tambah Data Customer Kunjungan'),
            ));
          await _ambilData();
          Navigator.pop(context);
          
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                  'Gagal Tambah Data Customer Kunjungan'),
            ));
          
        }


    }
  }

    void _showDialogCustomer() {
    // flutter defined function
    showDialog(
      context: context,
      builder: (BuildContext context) {

        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          // title: new Text("Daftar Barang"),
          // content: setupAlertDialoadContainer(context),
          content: StatefulBuilder(  // You need this, notice the parameters below:
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            // return Column(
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
                onChanged: (value) {
                  // print(editingController.text);
                  setState(() {

                    _cariCustomer(editingController.text);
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
            itemCount: _listCustomer.length,
            itemBuilder: (BuildContext context, int index) {
              DataCustomer customer = _listCustomer[index];
              return 
              ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _cus_nama.text = customer.cusNama;
                        _selectedCustomer = customer.cusKode;

                      });
                    },
                    title: Text(
                      '${customer.cusNama}'
                    ),
                    subtitle: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 8, 
                          ),
                          child: Text("Kode : ${customer.cusKode}"),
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

  void _showDialog(aksi, mkd_mk_id, mkd_cus_kode, cus_nama, id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        _cus_nama = TextEditingController(text: cus_nama == null ? '' : cus_nama);

        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          title: aksi == "Tambah" ? Text("Tambah Customer Kunjungan", style: TextStyle(fontSize: 15),) : Text("Ubah Customer Kunjungan", style: TextStyle(fontSize: 15),),
          content: StatefulBuilder(  
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 200.0, 
                width: 300.0, 
                child: 
                Column(children: [
                  SizedBox(height: 20,),
                  Padding(padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
                    child:
                    TextField(
                      controller: _cus_nama,
                      readOnly: true,
                      onTap: (() {
                        _showDialogCustomer();
                      }),
                      decoration: InputDecoration(
                      labelText: 'Nama Customer',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                        filled: true,
                        fillColor: Colors.white
                      

                      ),
                    )
                  ),
                  Padding(padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
                    child: 
                    ElevatedButton(
                      onPressed: () {
                        _validasiInput(aksi, mkd_mk_id, _selectedCustomer, _cus_nama.text, id);
                      },
                      child: aksi == 'Tambah' ? Text("Tambah Data") : Text("Ubah Data"),
                      )
                  )

                  
                
                ],)
              ),
            ],
          );
        }),
        );
      },
    );  
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(
              child: Icon(Icons.add), 
              onPressed: (){
                final aksi = 'Tambah';
                print(widget.mk_id);
                _showDialog(aksi, widget.mk_id, null, null, null);
              },
            ),

    );
  }

    Widget _buildBody(BuildContext context) {
    return 
    Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          _listRenKunjunganDetail.isEmpty ?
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
            itemCount: _listRenKunjunganDetail.length,
            itemBuilder: (BuildContext context, int index) {
              DataRencanaKunjunganDetail rencana_detail = _listRenKunjunganDetail[index];
              return
              ListTile(
                
                          
                  
                onTap: () {
                  
                  
                },
                trailing: 
                  FittedBox(
                      fit: BoxFit.fill,
                      child: Row(
                        children: [
                          // button edit 
                          IconButton(
                            onPressed: () {
                              final aksi = 'Ubah';
                              _showDialog(aksi, rencana_detail.mkdMkId, rencana_detail.mkdCusKode, rencana_detail.cusNama, rencana_detail.id);
                            },
                            icon: Icon(Icons.edit)
                          ),

                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: (){
                              AlertDialog hapus = AlertDialog(
                                title: Text("Perhatian"),
                                content: Container(
                                  height: 100, 
                                  child: Column(
                                    children: [
                                      Text(
                                        "Yakin ingin Menghapus Data ${rencana_detail.cusNama}"
                                      )
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: (){
                                      _hapusRencana(rencana_detail.id, index);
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
                    ),
                title: Text(rencana_detail.cusNama, style: TextStyle(fontWeight: FontWeight.bold),),
                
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
          Container( height: 102, width: MediaQuery.of(context).size.width,
          child: Column(
            
            children: [
              Text(
              "Detail Customer Kunjungan",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: mk_nama,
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