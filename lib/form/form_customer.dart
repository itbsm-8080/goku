import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:goku/models/so_customer_models.dart';
import 'package:goku/sales_order_detail.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:deep_pick/deep_pick.dart';
import '../config/app_config.dart';

class FormCustomer extends StatefulWidget {
  FormCustomer({super.key, this.dbase, this.sls_kode, this.nama});
  String? dbase;
  String? nama;
  String? sls_kode;

  @override
  State<FormCustomer> createState() => _FormCustomerState();
}

class _FormCustomerState extends State<FormCustomer> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController _cus_nama = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  String? _selectedCustomer;
  bool isLoading = false;

  List _listCustomer = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _ambilCustomer();
  }

  _ambilCustomer() async {
    var response = await http
        .post(Uri.parse('${AppConfig.baseUrl}/so/customer'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase
    });
    if (response.statusCode != 200) {
      return [];
    }

    List allCustomer =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSoCustomer> customerModels = [];
    allCustomer.forEach((element) {
      customerModels.add(DataSoCustomer(
        cusKode: element['cus_kode'],
        cusNama: element['cus_nama'],
      ));
    });

    setState(() {
      _listCustomer = customerModels;
    });
  }

  _cariCustomer(cus_nama) async {
    setState(() {
      isLoading = true;
    });
    final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/so/customer/cari"),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "dbase": widget.dbase,
          "cus_nama": cus_nama
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allCustomer =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSoCustomer> customerModels = [];
    allCustomer.forEach((element) {
      customerModels.add(DataSoCustomer(
        cusKode: element['cus_kode'],
        cusNama: element['cus_nama'],
      ));
    });

    setState(() {
      _listCustomer = customerModels;
      isLoading = false;
    });
  }

  _validasiSO(cus_kode) async {
    if (cus_kode == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Mohon Pilih Data Customer'),
      ));
    } else {
      _buatSO(cus_kode);
    }
  }

  _buatSO(cus_kode) async {
    var ambilKode =
        await http.post(Uri.parse('${AppConfig.baseUrl}/so'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "sls_kode": widget.sls_kode
    });
    final dataSO = jsonDecode(ambilKode.body);
    final kodeSO = pick(dataSO, 'data', 0, 'kode').asStringOrNull();
    print(kodeSO);
    var BuatSo = await http
        .post(Uri.parse('${AppConfig.baseUrl}/so/hdr/add'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "so_nomor": kodeSO,
      "so_sls_kode": widget.sls_kode,
      "so_cus_kode": cus_kode
    }).timeout(Duration(seconds: 60));
    print(BuatSo.statusCode);
    if (BuatSo.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.green,
        content: Text('Berhasil Membuat Sales Order'),
      ));
      // await _ambilSO();
      DateTime tgl = DateTime.now();
      String tanggal_saat_ini = DateFormat('yyyy-MM-dd').format(tgl).toString();
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => SalesOrderDetail(
                  dbase: widget.dbase,
                  sod_so_nomor: kodeSO,
                  cus_nama: _cus_nama.text,
                  so_tanggal: tanggal_saat_ini,
                  sls_kode: widget.sls_kode,
                  nama: widget.nama,
                )),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Gagal Membuat Sales Order'),
      ));
    }
  }

  void _showDialog() {
    // flutter defined function
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          // title: new Text("Daftar Barang"),
          // content: setupAlertDialoadContainer(context),
          content:
              StatefulBuilder(// You need this, notice the parameters below:
                  builder: (BuildContext context, StateSetter setState) {
            return Column(
              // return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    height: 400.0, // Change as per your requirement
                    width: 300.0, // Change as per your requirement
                    child: Column(
                      children: [
                        Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 15.0),
                            child: TextField(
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
                        Expanded(
                            child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          itemCount: _listCustomer.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataSoCustomer customer = _listCustomer[index];
                            return ListTile(
                              onTap: () {
                                Navigator.pop(context);
                                setState(() {
                                  _cus_nama.text = customer.cusNama;
                                  _selectedCustomer = customer.cusKode;
                                });
                              },
                              title: Text('${customer.cusNama}'),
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
                        ))
                      ],
                    )),
              ],
            );
          }),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildBody(context));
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
                "Form Buat SO",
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
                  padding: EdgeInsets.only(top: 30),
                  child: GestureDetector(
                    child: TextFormField(
                      controller: _cus_nama,
                      readOnly: true,
                      onTap: (() {
                        _showDialog();
                      }),
                      validator: (value) {
                        if (value == null) {
                          return 'Silahkan pilih Customer';
                        }
                      },
                      decoration: InputDecoration(
                          labelText: 'Pilih Customer',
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
                            _validasiSO(_selectedCustomer);
                          }),
                          child: Text('Tambah Sales Order',
                              style: TextStyle(fontSize: 20)),
                          style: ButtonStyle(
                            shape: MaterialStateProperty.all<
                                RoundedRectangleBorder>(RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.0),
                            )),
                            backgroundColor: MaterialStateProperty.all(Colors.blue[800]),
                            foregroundColor: MaterialStateProperty.all(Colors.white),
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
