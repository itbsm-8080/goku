import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:deep_pick/deep_pick.dart';
import 'package:goku/form/form_setoran.dart';
import 'package:goku/models/setoran_models.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'config/app_config.dart';

class Setoran extends StatefulWidget {
  Setoran({super.key, this.nama, this.dbase});
  String? nama;
  String? dbase;

  @override
  State<Setoran> createState() => _SetoranState();
}

class _SetoranState extends State<Setoran> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController tanggal = TextEditingController();
  TextEditingController nama_sales = TextEditingController();
  String? _total_setor;

  List _listSetoran = [];

  @override
  void initState() {
    initializeDateFormatting();
    DateTime tgl = DateTime.now();
    String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
    tanggal = TextEditingController(text: tanggal_final);
    nama_sales = TextEditingController(text: widget.nama);
    _ambilData();
    // TODO: implement initState
    super.initState();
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

  _ambilData() async {
    DateTime tgl = DateTime.now();
    String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/setoran"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "sales": widget.nama,
      "tanggal": tanggal_final
    });
    if (response.statusCode != 200) {
      return [];
    }
    List allDataSetoran =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSetoran> dataSetoranModels = [];
    allDataSetoran.forEach((element) {
      dataSetoranModels.add(DataSetoran(
          nomorSetoran: element['nomor_setoran'],
          customer: element['customer'],
          cusKode: element['Cus_kode'],
          tanggal: element['tanggal'],
          nilai: element['nilai'],
          sales: element['sales']));
    });
    int total = 0;
    for (var i = 0; i < allDataSetoran.length; i++) {
      total += int.tryParse(allDataSetoran[i]["nilai"]) ?? 0;
    }

    setState(() {
      _listSetoran = dataSetoranModels;
      _total_setor = total.toString();
    });
  }

  _cariData(tanggal) async {
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/setoran"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "sales": widget.nama,
      "tanggal": tanggal
    });
    if (response.statusCode != 200) {
      return [];
    }
    List allDataSetoran =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSetoran> dataSetoranModels = [];
    allDataSetoran.forEach((element) {
      dataSetoranModels.add(DataSetoran(
          nomorSetoran: element['nomor_setoran'],
          customer: element['customer'],
          cusKode: element['Cus_kode'],
          tanggal: element['tanggal'],
          nilai: element['nilai'],
          sales: element['sales']));
    });
    int total = 0;
    for (var i = 0; i < allDataSetoran.length; i++) {
      total += int.tryParse(allDataSetoran[i]["nilai"]) ?? 0;
    }

    setState(() {
      _listSetoran = dataSetoranModels;
      _total_setor = total.toString();
    });
  }

  Future _formTambah() async {
    var result = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => FormSetoran(
                  dbase: widget.dbase,
                  nama: widget.nama,
                )));
    if (result == 'save') {
      await _ambilData();
    }
  }

  Future _formUbah(DataSetoran setoran, cusNama) async {
    var result = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => FormSetoran(
                  dbase: widget.dbase,
                  nama: widget.nama,
                  setoran: setoran,
                  cus_nama: cusNama,
                )));
    if (result == 'update') {
      await _ambilData();
    }
  }

  Future _hapusSetoran(nomor_surat, int position) async {
    final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/setoran/delete"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "nomor_surat": nomor_surat
        });

    final output = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.green,
        content: Text('Berhasil hapus Data Setoran'),
      ));
      setState(() {
        _listSetoran.removeAt(position);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Gagal hapus Data Setoran'),
      ));
    }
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
                child: _total_setor == null
                    ? Text(
                        "Total Setoran Rp ${_total_setor}",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold),
                      )
                    : Text(
                        "Total Setoran Rp ${formatAmount(_total_setor)}",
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
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          _formTambah();
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          _listSetoran.isEmpty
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
                      itemCount: _listSetoran.length,
                      itemBuilder: (BuildContext context, int index) {
                        DataSetoran setoran = _listSetoran[index];
                        DateTime tanggal =
                            DateFormat('yyyy-MM-dd').parse(setoran.tanggal);
                        String tanggal_final =
                            DateFormat('yyyy-MM-dd').format(tanggal).toString();
                        DateTime tgl = DateTime.now();
                        String tanggal_saat_ini =
                            DateFormat('yyyy-MM-dd').format(tgl).toString();

                        return ListTile(
                          onTap: () {},
                          trailing: tanggal_final == tanggal_saat_ini
                              ? FittedBox(
                                  fit: BoxFit.fill,
                                  child: Row(
                                    children: [
                                      // button edit
                                      IconButton(
                                          onPressed: () {
                                            _formUbah(
                                                setoran, setoran.customer);
                                          },
                                          icon: Icon(Icons.edit)),
                                      // button hapus
                                      IconButton(
                                        icon: Icon(Icons.delete),
                                        onPressed: () {
                                          //membuat dialog konfirmasi hapus
                                          AlertDialog hapus = AlertDialog(
                                            title: Text("Perhatian"),
                                            content: Container(
                                              height: 100,
                                              child: Column(
                                                children: [
                                                  Text(
                                                      "Yakin ingin Menghapus Data ${setoran.nomorSetoran}")
                                                ],
                                              ),
                                            ),
                                            //terdapat 2 button.
                                            //jika ya maka jalankan _deleteKontak() dan tutup dialog
                                            //jika tidak maka tutup dialog
                                            actions: [
                                              TextButton(
                                                  onPressed: () {
                                                    _hapusSetoran(
                                                        setoran.nomorSetoran,
                                                        index);
                                                    Navigator.pop(context);
                                                  },
                                                  child: Text("Ya")),
                                              TextButton(
                                                child: Text('Tidak'),
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                              ),
                                            ],
                                          );
                                          showDialog(
                                              context: context,
                                              builder: (context) => hapus);
                                        },
                                      )
                                    ],
                                  ),
                                )
                              : FittedBox(
                                  fit: BoxFit.fill,
                                  child: Row(
                                    children: [
                                      // button hapus
                                      IconButton(
                                        icon:
                                            Icon(Icons.remove_red_eye_rounded),
                                        onPressed: () {
                                          //membuat dialog konfirmasi hapus
                                          AlertDialog hapus = AlertDialog(
                                            title: Text("Informasi"),
                                            content: Container(
                                              height: 100,
                                              child: Column(
                                                children: [
                                                  Text(
                                                      "Maaf anda hanya diperkenankan untuk mengubah atau menghapus data hari ini")
                                                ],
                                              ),
                                            ),
                                            //terdapat 2 button.
                                            //jika ya maka jalankan _deleteKontak() dan tutup dialog
                                            //jika tidak maka tutup dialog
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
                                              builder: (context) => hapus);
                                        },
                                      )
                                    ],
                                  ),
                                ),
                          title: Text(
                            setoran.nomorSetoran,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                  padding: EdgeInsets.only(top: 5),
                                  child: Text(setoran.customer)),
                              Padding(
                                  padding: EdgeInsets.only(top: 5),
                                  child: Text(
                                      'Rp. ${formatAmount(setoran.nilai)}')),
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
        // borderRadius: BorderRadius.only(
        //   bottomLeft: Radius.circular(20.0),
        //   bottomRight: Radius.circular(20.0),
        // ),
        color: Colors.blue[800],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 166,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Setoran Tunai",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: TextField(
                    readOnly: true,
                    controller: nama_sales,
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white),
                  )),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                          // child: SizedBox(
                          child: TextField(
                            controller: tanggal,
                            decoration: InputDecoration(
                                suffixIcon: Icon(
                                  Icons.calendar_today,
                                  color: Colors.blue[800],
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                filled: true,
                                fillColor: Colors.white),
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2101));

                              if (pickedDate != null) {
                                print(pickedDate);
                                String formattedDate =
                                    DateFormat('yyyy-MM-dd').format(pickedDate);
                                print(formattedDate);

                                setState(() {
                                  tanggal.text = formattedDate;
                                });
                              } else {
                                print("Date is not selected");
                              }
                            },
                          ))),
                  Flexible(
                      child: Padding(
                    padding: EdgeInsets.fromLTRB(50, 10, 20, 0),
                    child: SizedBox(
                      width: 100,
                      child: ElevatedButton(
                        onPressed: () {
                          _cariData(tanggal.text);
                        },
                        child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightGreen[500]),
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
