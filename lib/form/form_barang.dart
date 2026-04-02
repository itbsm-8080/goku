import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:goku/form/form_pilih_barang.dart';
import 'package:goku/models/so_customer_models.dart';
import 'package:goku/models/so_dtl_models.dart';
import 'package:goku/models/stock_models.dart';
import 'package:goku/sales_order_detail.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:deep_pick/deep_pick.dart';
import 'dart:convert';
import '../config/app_config.dart';

class FormBarang extends StatefulWidget {
  FormBarang(
      {super.key,
      this.dbase,
      this.sod_so_nomor,
      this.barang,
      this.selectedBarang,
      this.nama_barang,
      this.satuan_barang,
      this.cus_nama,
      this.so_tanggal,
      this.nama,
      this.sls_kode});
  String? dbase;
  String? sod_so_nomor;
  DataSoDtl? barang;
  String? selectedBarang;
  String? nama_barang;
  String? satuan_barang;
  String? so_tanggal;
  String? cus_nama;
  String? nama;
  String? sls_kode;

  @override
  State<FormBarang> createState() => _FormBarangState();
}

class _FormBarangState extends State<FormBarang> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController nama_barang = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  TextEditingController _sod_qty = TextEditingController();

  String? _selectedBarang;
  String? _selectedBarangSatuan;

  bool isLoading = false;

  List _listDataBarang = [];
  List _listSalesOrderDetail = [];
  List _listbuatSearch = [];

  @override
  void initState() {
    // TODO: implement initState
    nama_barang = TextEditingController(
        text: widget.nama_barang != null
            ? widget.nama_barang
            : widget.barang == null
                ? ''
                : widget.barang!.brgNama);
    _sod_qty = TextEditingController(
        text: widget.barang == null ? '' : widget.barang!.sodQty.toString());
    _selectedBarang = widget.selectedBarang != null
        ? widget.selectedBarang
        : widget.barang == null
            ? null
            : widget.barang!.sodBrgKode.toString();
    _selectedBarangSatuan = widget.satuan_barang != null
        ? widget.satuan_barang
        : widget.barang == null
            ? null
            : widget.barang!.sodBrgSatuan;

    super.initState();
    _ambilBarang();
    _ambilSODtl();
  }

  _ambilSODtl() async {
    var response = await http
        .post(Uri.parse('${AppConfig.baseUrl}/so/dtl'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "so_nomor": widget.sod_so_nomor
    });
    if (response.statusCode != 200) {
      return [];
    }

    List allSODtl = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataSoDtl> soDtlModels = [];
    allSODtl.forEach((element) {
      soDtlModels.add(DataSoDtl(
          sodSoNomor: element['sod_so_nomor'],
          sodBrgKode: element['sod_brg_kode'],
          sodBrgSatuan: element['sod_brg_satuan'],
          sodQty: element['sod_qty'],
          brgNama: element['brg_nama']));
    });

    setState(() {
      _listbuatSearch = allSODtl;
      _listSalesOrderDetail = soDtlModels;
    });
  }

  _ambilBarang() async {
    setState(() {
      isLoading = true;
    });
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/stock"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase
    }).timeout(Duration(seconds: 60));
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
          stockBarang: element['stock_barang']));
    });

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
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/stock/cek"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "dbase": widget.dbase,
      "brg_nama": brg_nama
    });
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
          stockBarang: element['stock_barang']));
    });

    setState(() {
      isLoading = false;
      _listDataBarang = dataStockModels;
    });
  }

  _validasiInput(sod_so_nomor, brg_nama, brg_kode, brg_satuan, qty) async {
    final a = _listbuatSearch
        .where((element) => element['brg_nama'] == brg_nama)
        .toList();
    if (a.isNotEmpty == true && widget.barang == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text(
            'Barang Sudah ada, silahkan menambah stock melalui tombol Ubah.'),
      ));
    } else if (brg_nama == '' || qty == '') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Mohon Isi Formulir dengan Lengka !'),
      ));
    } else {
      _tambahUbahData(sod_so_nomor, brg_nama, brg_kode, brg_satuan, qty);
    }
  }

  _tambahUbahData(sod_so_nomor, brg_nama, brg_kode, brg_satuan, qty) async {
    if (widget.barang != null) {
      final response = await http
          .post(Uri.parse("${AppConfig.baseUrl}/so/dtl/edit"), headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      }, body: {
        "dbase": widget.dbase,
        "sod_so_nomor": sod_so_nomor,
        "sod_brg_kode": brg_kode.toString(),
        "sod_brg_satuan": brg_satuan,
        "sod_qty": qty
      });

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Berhasil Ubah Data Barang'),
        ));
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => SalesOrderDetail(
                      dbase: widget.dbase,
                      cus_nama: widget.cus_nama,
                      nama: widget.nama,
                      sls_kode: widget.sls_kode,
                      so_tanggal: widget.so_tanggal,
                      sod_so_nomor: widget.sod_so_nomor,
                    )));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal Ubah Data Barang'),
        ));
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => SalesOrderDetail(
                      dbase: widget.dbase,
                      cus_nama: widget.cus_nama,
                      nama: widget.nama,
                      sls_kode: widget.sls_kode,
                      so_tanggal: widget.so_tanggal,
                      sod_so_nomor: widget.sod_so_nomor,
                    )));
      }
    } else {
      final response = await http
          .post(Uri.parse("${AppConfig.baseUrl}/so/dtl/add"), headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      }, body: {
        "dbase": widget.dbase,
        "sod_so_nomor": sod_so_nomor,
        "sod_brg_kode": brg_kode,
        "sod_brg_satuan": brg_satuan,
        "sod_qty": qty
      });
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Berhasil Tambah Data Barang'),
        ));
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => SalesOrderDetail(
                      dbase: widget.dbase,
                      cus_nama: widget.cus_nama,
                      nama: widget.nama,
                      sls_kode: widget.sls_kode,
                      so_tanggal: widget.so_tanggal,
                      sod_so_nomor: widget.sod_so_nomor,
                    )));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal Tambah Data Barang'),
        ));
      }
    }
  }

  //   void _showDialog() {
  //   // flutter defined function
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {

  //       return AlertDialog(
  //         contentPadding: EdgeInsets.all(10),
  //         content: StatefulBuilder(  // You need this, notice the parameters below:
  //       builder: (BuildContext context, StateSetter setState) {
  //         return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Container(
  //         height: 400.0, // Change as per your requirement
  //         width: 300.0, // Change as per your requirement
  //         child:
  //         Column(children: [
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 15.0),
  //             child:
  //             TextField(

  //               controller: editingController,
  //               cursorColor: Color(0xff4b260c),
  //               onChanged: (value) {
  //                 // print(editingController.text);
  //                 setState(() {

  //                   _cariBarang(editingController.text);
  //                 });
  //               },
  //               decoration: InputDecoration(

  //                   labelText: 'Cari',
  //                   suffixIcon: Icon(Icons.search),
  //                   suffixIconColor: Color(0xff4b260c),

  //           ))),

  //           Expanded(child:
  //           ListView.builder(
  //           shrinkWrap: true,
  //           scrollDirection: Axis.vertical,
  //           itemCount: _listDataBarang.length,
  //           itemBuilder: (BuildContext context, int index) {
  //             DataStock stock = _listDataBarang[index];
  //             return
  //             ListTile(
  //                   onTap: () {
  //                     Navigator.pop(context);
  //                     setState(() {
  //                       nama_barang.text = stock.brgNama;
  //                       _selectedBarang = stock.brgKode.toString();
  //                       _selectedBarangSatuan = stock.brgSatuan;

  //                     });
  //                   },
  //                   title: Text(
  //                     '${stock.brgNama}'
  //                   ),
  //                   subtitle: Column(
  //                     mainAxisAlignment: MainAxisAlignment.start,
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Padding(
  //                         padding: const EdgeInsets.only(
  //                           top: 8,
  //                         ),
  //                         child: Text("Kode : ${stock.brgKode}"),
  //                       ),
  //                     ],
  //                   ),

  //                 );
  //           },
  //         ) )
  //         ],)
  //       ),
  //     ],
  //   );

  //       }),
  //       );
  //     },
  //   );
  // }

  Future<bool> _onWillPop() async {
    return (await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => SalesOrderDetail(
                      dbase: widget.dbase,
                      cus_nama: widget.cus_nama,
                      nama: widget.nama,
                      sls_kode: widget.sls_kode,
                      so_tanggal: widget.so_tanggal,
                      sod_so_nomor: widget.sod_so_nomor,
                    )))) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _onWillPop, child: Scaffold(body: _buildBody(context)));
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
                "Form Barang",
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
                  padding: EdgeInsets.only(top: 20),
                  child: GestureDetector(
                    child: TextFormField(
                      controller: nama_barang,
                      readOnly: true,
                      onTap: (() {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => FormPilihBarang(
                                    dbase: widget.dbase,
                                    sod_so_nomor: widget.sod_so_nomor,
                                    barang: widget.barang,
                                    so_tanggal: widget.so_tanggal,
                                    cus_nama: widget.cus_nama,
                                    nama: widget.nama,
                                    sls_kode: widget.sls_kode)));
                      }),
                      validator: (value) {
                        if (value == null) {
                          return 'Silahkan pilih Barang';
                        }
                      },
                      decoration: InputDecoration(
                          labelText: 'Pilih Barang',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          )),
                    ),
                  )),
              Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: TextField(
                    controller: _sod_qty,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                        labelText: 'Jumlah Barang',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white),
                  )),
              Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: SizedBox(
                      width: 500,
                      height: 50,
                      child: ElevatedButton(
                          onPressed: (() {
                            _validasiInput(
                                widget.sod_so_nomor,
                                nama_barang.text,
                                _selectedBarang,
                                _selectedBarangSatuan,
                                _sod_qty.text);
                          }),
                          child: (widget.barang == null)
                              ? Text('Tambah Barang',
                                  style: TextStyle(fontSize: 20))
                              : Text('Update', style: TextStyle(fontSize: 20)),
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
