import 'package:flutter/material.dart';
import 'package:goku/models/rencana_kunjungan_models.dart';
import 'package:goku/rencana_kunjungan_detail.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';


class RencanaKunjungan extends StatefulWidget {
  RencanaKunjungan({super.key, this.dbase, this.nama, this.cabang});
  String? dbase;
  String? cabang;
  String? nama;

  @override
  State<RencanaKunjungan> createState() => _RencanaKunjunganState();
}

class _RencanaKunjunganState extends State<RencanaKunjungan> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController nama_sales = TextEditingController();
  TextEditingController mk_nama = TextEditingController();
  List _listRenKunjungan = [];

  @override
  void initState() {
    nama_sales = TextEditingController(text: widget.nama);
    _ambilData();
    super.initState();
  }

  _ambilData() async {
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/rencana/nama"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "mk_sls_nama" : widget.nama, "mk_cbg_kode" : widget.cabang });
    if (response.statusCode != 200) {
      return [];
    }
    List allDatarRencanaKunjungan =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataRencanaKunjungan> dataRencanaKunjunganModels = [];
    allDatarRencanaKunjungan.forEach((element) {
      dataRencanaKunjunganModels.add(DataRencanaKunjungan(
        mkId: element['mk_id'],
        mkSlsNama: element['mk_sls_nama'],
        mkCbgKode: element['mk_cbg_kode'],
        mkNama: element['mk_nama']

        ));
    }
    );


    setState(() {
      _listRenKunjungan = dataRencanaKunjunganModels;

    });
  }


  _hapusRencana(mk_id, position) async {

    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/rencana/delete"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "mk_id" : mk_id.toString() });
    
    final output = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
              'Berhasil hapus Data Rencana Kunjungan'),
        ));
    setState(() {
      _listRenKunjungan.removeAt(position);
    });      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Gagal hapus Data Rencana Kunjungan'),
        ));
      
    }

  }

    _validasiInput(aksi, mk_id, mk_sls_nama, mk_cbg_kode, mk_nama) async{

    if ( mk_nama == '' ){
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Mohon Isi Nama Rencana Kunjungan !'),
          ));
    }else {
      _tambahUbahData(aksi, mk_id, mk_sls_nama, mk_cbg_kode, mk_nama);
    }

  }

  _tambahUbahData(aksi, mk_id, mk_sls_nama, mk_cbg_kode, mk_nama) async {
    if (aksi == 'Ubah') {
      final response = await http.post(
      Uri.parse("${AppConfig.baseUrl}/rencana/edit"
      ),
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body:
          {
            "mk_id": mk_id.toString(),
            "mk_sls_nama": mk_sls_nama,
            "mk_cbg_kode": mk_cbg_kode,
            "mk_nama": mk_nama
      });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Colors.green,
            content: Text(
                'Berhasil Ubah Data Rencana Kunjungan'),
          ));
          await _ambilData();
          Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Colors.red,
            content: Text(
                'Gagal Ubah Data Rencana Kunjungan'),
          ));
        Navigator.pop(context);
        
      }

    } else {

      final response = await http.post(
      Uri.parse("${AppConfig.baseUrl}/rencana/add"
      ),
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body:
          {
            "mk_sls_nama": mk_sls_nama,
            "mk_cbg_kode": mk_cbg_kode,
            "mk_nama": mk_nama
      });
      if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                  'Berhasil Tambah Data Setoran'),
            ));
          await _ambilData();
          Navigator.pop(context);
          
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                  'Gagal Tambah Data Setoran'),
            ));
          
        }


    }
  } 

  void _showDialog(aksi, nama, id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        mk_nama = TextEditingController(text: nama == null ? '' : nama);

        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          title: aksi == "Tambah" ? Text("Tambah Rencana Kunjungan", style: TextStyle(fontSize: 15),) : Text("Ubah Rencana Kunjungan", style: TextStyle(fontSize: 15),),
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
                      controller: mk_nama,
                      decoration: InputDecoration(
                      labelText: 'Nama Kunjungan',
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
                        _validasiInput(aksi, id, widget.nama, widget.cabang, mk_nama.text);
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
                _showDialog(aksi, null, null);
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
          _listRenKunjungan.isEmpty ?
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
            itemCount: _listRenKunjungan.length,
            itemBuilder: (BuildContext context, int index) {
              DataRencanaKunjungan rencana = _listRenKunjungan[index];
              return
              ListTile(
                
                          
                  
                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => RencanaKunjunganDetail(nama: widget.nama, dbase: widget.dbase, cabang: widget.cabang, mk_id: rencana.mkId.toString(), mk_nama: rencana.mkNama,))
                  );
                  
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
                              _showDialog(aksi, rencana.mkNama, rencana.mkId);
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
                                        "Yakin ingin Menghapus Data ${rencana.mkNama}"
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
                                      _hapusRencana(rencana.mkId, index);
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
                                MaterialPageRoute(builder: (context) => RencanaKunjunganDetail(nama: widget.nama, dbase: widget.dbase, cabang: widget.cabang, mk_id: rencana.mkId.toString(), mk_nama: rencana.mkNama,))
                              );
                            },
                            icon: Icon(Icons.arrow_forward_ios)
                          ),
                        ],
                      ),
                    ),
                title: Text(rencana.mkNama, style: TextStyle(fontWeight: FontWeight.bold),),
                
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
              "Rencana Kunjungan",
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
            
            
          ]),)
        ],
      ),
    );
  }


}