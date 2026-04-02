import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/services.dart';
import 'package:goku/models/customer_model.dart';
import 'package:goku/models/setoran_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../config/app_config.dart';




class FormSetoran extends StatefulWidget {
  FormSetoran({super.key, this.dbase, this.nama, this.setoran, this.cus_nama});
  String? dbase;
  String? nama;
  String? cus_nama;
  String? _nomor;
  final DataSetoran? setoran;

  @override
  State<FormSetoran> createState() => _FormSetoranState();
}

class _FormSetoranState extends State<FormSetoran> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController nomor_setoran = TextEditingController();
  TextEditingController? customer;
  TextEditingController tanggal = TextEditingController(); 
  TextEditingController nilai =  TextEditingController();
  String? _sls_kode;
  String? _selectedCustomer;
  TextEditingController _customer = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController editingController = TextEditingController();
  List _listCustomer = [];


  @override
  void initState() {
    initializeDateFormatting();
    if (widget.setoran == null) {
      _ambilKodeSales();
      DateTime tgl = DateTime.now();
      String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
      tanggal = TextEditingController(text: tanggal_final);
    } else {
      DateTime tgl = DateFormat('yyyy-MM-dd').parse(widget.setoran!.tanggal);
      String tanggal_final = DateFormat('yyyy-MM-dd').format(tgl).toString();
      tanggal = TextEditingController(text: tanggal_final);
    }
    _ambilCustomer();

    nomor_setoran = TextEditingController(text: widget.setoran == null ? '' : widget.setoran!.nomorSetoran);

    nilai = TextEditingController(text: widget.setoran == null ? '' : widget.setoran!.nilai);
    _customer = TextEditingController(text: widget.setoran == null ? '' : widget.cus_nama);

    _selectedCustomer = widget.setoran == null ? null : widget.setoran!.cusKode;


    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  _validasiInput(nomor_setoran, cus_kode, tanggal, user, nilai) async{

    if ( (nomor_setoran == '') || (cus_kode == '') || (tanggal == '') || (user == '') || (nilai == '') ){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Mohon lengkapi formulir diatas !'),
          ));
    }else {
      _tambahUbahData(nomor_setoran, cus_kode, tanggal, user, nilai);
    }

  }
  _tambahUbahData(nomor_setoran, cus_kode, tanggal, user, nilai) async {
    DateTime tgl_ini = DateTime.now();
    String tgl_ini_str = DateFormat('yyyy-MM-dd').format(tgl_ini).toString();
    if (tanggal == tgl_ini_str){
      if (widget.setoran != null) {
        final tgl_inpt = DateTime.now().toString();
        final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/setoran/edit"
        ),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body:
            { 
              "nomor_setoran": nomor_setoran,
              "cus_kode": cus_kode,
              "tanggal": tgl_inpt,
              "sales": user,
              "nilai": nilai
        });

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                  'Berhasil Ubah Data Setoran'),
            ));
          Navigator.pop(context, 'update');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                  'Gagal Ubah Data Setoran'),
            ));
          
        }

      } else {
        final tgl_inpt = DateTime.now().toString();
        
        final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/setoran/add"
        ),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body:
            { 
              "nomor_setoran": nomor_setoran,
              "cus_kode": cus_kode,
              "tanggal": tgl_inpt,
              "sales": user,
              "nilai": nilai
        });
        DateTime tgl = DateTime.now();
        String tanggal_second = DateFormat('HH:mm:ss').format(tgl).toString();
        String tanggal_final = DateFormat.yMMMMEEEEd('id').format(tgl).toString();
        final message = "$user telah melakukan Setoran dari Customer ${_customer.text} pada $tanggal_second $tanggal_final dengan jumlah Rp. $nilai";


        // final sendWa = await http.post(
        // Uri.parse("http://188.166.226.122:8084/send"
        // ),
        // headers: {
        //   "Content-Type": "application/x-www-form-urlencoded",
        // },
        // body:
        //     { 
        //       "phone": "6289505654708@c.us",
        //       "message": message,
        // });

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                  'Berhasil Tambah Data Setoran'),
            ));
          Navigator.pop(context, 'save');
          
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                  'Gagal Tambah Data Setoran'),
            ));
          
        }

      }
    } else {

      AlertDialog hapus = AlertDialog(
        title: Text("Perhatian"),
        content: Container(
          height: 100, 
          child: Column(
            children: [
              Text(
                "Maaf anda hanya diperkenankan untuk memasukkan Data Setoran hari ini saja "
              )
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: (){
              Navigator.pop(context);
            }, 
            child: Text("Ya")
          )
        ],
      );
      showDialog(context: context, builder: (context) => hapus);

    }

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

  _ambilKodeSales() async {
    final response = await http.post(
    Uri.parse("${AppConfig.baseUrl}/salesman/nama"
    ),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "dbase" : widget.dbase, "sls_nama": widget.nama });
    if (response.statusCode != 200) {
      return [];
    }
    final data = jsonDecode(response.body);
    final sls_kode = pick(data, 'data', 0, 'sls_kode').asStringOrNull();
    final ambilStrnKode =
        await http.post(Uri.parse('${AppConfig.baseUrl}/setoran/kode'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body:
        { "sls_kode": sls_kode });
    final datakode = jsonDecode(ambilStrnKode.body);
    final kode = pick(datakode, 'data', 0, 'kode').asStringOrNull();
    if (mounted) {
      setState(() {
        nomor_setoran = TextEditingController(text: kode);
        _sls_kode = sls_kode;
      });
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
                        _customer.text = customer.cusNama;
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
          Container( height: 25, width: MediaQuery.of(context).size.width,
          child: Column(children: [
            Text(
              "Form Tambah Setoran",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
          ]),)
         
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return 
    SingleChildScrollView(
    child:
    Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          
          Container(
            padding: EdgeInsets.fromLTRB(15, 20, 15, 0),
            child:
             Column(
              children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: 20,
                ),
                child: TextFormField(
                  readOnly: true,
                  controller: nomor_setoran,
                  decoration: InputDecoration(
                      labelText: 'Nomor Setoran',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      )),
                ),
              ),
              Padding(padding: EdgeInsets.only(top: 20),
              child: 
              GestureDetector(
               child: 
               TextFormField(
                controller: _customer,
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
           ) 

              
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 20,
                ),
                child: 
                TextField(
                    controller: tanggal,
                    decoration: InputDecoration( 
                      
                      icon: Icon(Icons.calendar_today), 
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      labelText: "Masukkan Tanggal"
                    ),
                    readOnly: true,  
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        
                          context: context, initialDate: DateTime.now(),
                          firstDate: DateTime(2000), 
                          lastDate: DateTime(2101)
                      );
                      
                      if(pickedDate != null ){
                          print(pickedDate);  
                          String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate); 
                          print(formattedDate); 
                            
                          setState(() {
                            tanggal.text = formattedDate;  
                          });
                      }else{
                          print("Date is not selected");
                      }
                    },
                )
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 20,
                ),
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  controller: nilai,
                  inputFormatters: [DecimalFormatter()],
                  onChanged: (value) {
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Silahkan Masukkan Nilai';
                    }
                  },
                  decoration: InputDecoration(
                      labelText: 'Nilai',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      )),
                ),
              ),
              Padding(padding: EdgeInsets.only(top: 20),
              child: SizedBox( width: 500, height: 50  ,child: ElevatedButton(
                  onPressed: (() {
                    _validasiInput(nomor_setoran.text, _selectedCustomer, tanggal.text, widget.nama, nilai.text.replaceAll(',', ''));
                  }), child: (widget.setoran == null)
                  ? 
                  Text(
                      'Tambah Setoran',
                      style: TextStyle(fontSize: 20))
                    
                  : Text(
                      'Update',
                      style: TextStyle(fontSize: 20)),
                    
                  style: ButtonStyle(
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    )
                  ),
                    backgroundColor: MaterialStateProperty.all(Colors.blue[800]),
                    foregroundColor: MaterialStateProperty.all(Colors.white),
                  
                  )
              )
                  )
              
              ),

              SizedBox(height: 100,)

            ]),
          )
                
        ],
      ),
    ));
  }



}



class DecimalFormatter extends TextInputFormatter {
  final int decimalDigits;

  DecimalFormatter({this.decimalDigits = 2}) : assert(decimalDigits >= 0);

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, 
    TextEditingValue newValue,) {

      String newText;

      if (decimalDigits == 0) {
        newText = newValue.text.replaceAll(RegExp('[^0-9]'), '');
      }
      else {
        newText = newValue.text.replaceAll(RegExp('[^0-9\.]'), '');
      }

      if(newText.contains('.')) {
        //in case if user's first input is "."
        if (newText.trim() == '.') {
          return newValue.copyWith(
            text: '0.',
            selection: TextSelection.collapsed(offset: 2),
          );
        }
        //in case if user tries to input multiple "."s or tries to input 
        //more than the decimal place
        else if (
          (newText.split(".").length > 2) 
          || (newText.split(".")[1].length > this.decimalDigits)
        ) {
          return oldValue;
        }
        else return newValue;
      }

      //in case if input is empty or zero
      if (newText.trim() == '' || newText.trim() == '0') {
        return newValue.copyWith(text: '');
      } 
      else if (int.parse(newText) < 1) {
        return newValue.copyWith(text: '');
      }

      double newDouble = double.parse(newText);
      var selectionIndexFromTheRight =
        newValue.text.length - newValue.selection.end;

      String newString = NumberFormat("#,##0.##").format(newDouble);

      return TextEditingValue(
        text: newString,
        selection: TextSelection.collapsed(
          offset: newString.length - selectionIndexFromTheRight,
        ),
      );
    }
}