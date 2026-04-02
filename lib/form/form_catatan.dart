import 'package:flutter/material.dart';
import 'package:goku/rekap_visit.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import '../config/app_config.dart';

class FormCatatan extends StatefulWidget {
  FormCatatan(
      {super.key, this.id, this.catatan, this.tgl_catatan, this.status_kirim});
  int? id;
  String? catatan;
  String? tgl_catatan;
  int? status_kirim;

  @override
  State<FormCatatan> createState() => _FormCatatanState();
}

class _FormCatatanState extends State<FormCatatan> {
  final TextStyle whiteText = const TextStyle(color: Colors.white);
  TextEditingController _catatan = TextEditingController();

  @override
  void initState() {
    super.initState();
    _catatan = TextEditingController(
        text: widget.catatan == null ? '' : widget.catatan);
  }

  _validasiInput(catatan) async {
    if (catatan == '') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Mohon Masukkan Catatan'),
      ));
    } else {
      _kirimData(catatan);
    }
  }

  _kirimData(catatan) async {
    if (widget.catatan != null) {
      final response = await http.post(
          Uri.parse("${AppConfig.baseUrl}/catatanvisit"),
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          body: {
            "id": widget.id.toString(),
            "catatan": catatan,
          });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Berhasil Ubah Data Catatan'),
        ));
        Navigator.pop(context, 'done');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal Ubah Data Catatan'),
        ));
      }
    } else {
      final response = await http.post(
          Uri.parse("${AppConfig.baseUrl}/catatanvisit"),
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          body: {
            "id": widget.id.toString(),
            "catatan": catatan,
          });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Berhasil Tambah Data Catatan'),
        ));
        Navigator.pop(context, 'done');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal Tambah Data Catatan'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
    );
  }

  Container _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 50.0, 0, 32.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.0),
          bottomRight: Radius.circular(20.0),
        ),
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 25,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Form Tambah Catatan",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
            ]),
          )
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
        child: Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          Container(
            padding: EdgeInsets.fromLTRB(15, 20, 15, 0),
            child: Column(children: [
              Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: GestureDetector(
                    child: TextFormField(
                      minLines: 10,
                      maxLines: 20,
                      controller: _catatan,
                      decoration: InputDecoration(
                          border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      )),
                    ),
                  )),
              Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: SizedBox(
                      width: 500,
                      height: 50,
                      child: ElevatedButton(
                          onPressed: (() {
                            DateTime tanggal = DateFormat('yyyy-MM-dd')
                                .parse(widget.tgl_catatan!);
                            String tanggal_final = DateFormat('yyyy-MM-dd')
                                .format(tanggal)
                                .toString();
                            DateTime tgl = DateTime.now();
                            String tanggal_saat_ini =
                                DateFormat('yyyy-MM-dd').format(tgl).toString();
                            print(widget.status_kirim);

                            if (widget.status_kirim == 1) {
                              AlertDialog alert = AlertDialog(
                                title: Text("Informasi"),
                                content: Container(
                                  height: 100,
                                  child: Column(
                                    children: [
                                      Text(
                                          "Maaf anda hanya diperkenankan mengubah data yang belum dikirim")
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text("Ya")),
                                ],
                              );
                              showDialog(
                                  context: context,
                                  builder: (context) => alert);
                            } else if (tanggal_final == tanggal_saat_ini) {
                              _validasiInput(_catatan.text);
                            } else {
                              AlertDialog alert = AlertDialog(
                                title: Text("Informasi"),
                                content: Container(
                                  height: 100,
                                  child: Column(
                                    children: [
                                      Text(
                                          "Maaf anda hanya diperkenankan untuk mengubah atau menambah   data hari ini")
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text("Ya")),
                                ],
                              );
                              showDialog(
                                  context: context,
                                  builder: (context) => alert);
                            }
                            print(tanggal);
                            print(tanggal_saat_ini);
                          }),
                          child: widget.catatan == null
                              ? Text('Tambah Catatan',
                                  style: TextStyle(fontSize: 20))
                              : Text('Ubah Catatan',
                                  style: TextStyle(fontSize: 20)),
                          style: ButtonStyle(
                            shape: MaterialStateProperty.all<
                                RoundedRectangleBorder>(RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.0),
                            )),
                          )))),
              SizedBox(
                height: 100,
              )
            ]),
          )
        ],
      ),
    ));
  }
}
