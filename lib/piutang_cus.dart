import 'package:flutter/material.dart';
import 'package:goku/models/piutang_cus_models.dart';
import 'package:goku/piutang_fp.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/app_config.dart';


class PiutangCus extends StatefulWidget {
  PiutangCus({super.key, this.cus_nama, this.dbase, this.sls_nama, this.tgl_jatuh_tempo, this.total});
  String? dbase;
  String? cus_nama;
  String? sls_nama;
  String? tgl_jatuh_tempo;
  String? total;

  @override
  State<PiutangCus> createState() => _PiutangCusState();
}

class _PiutangCusState extends State<PiutangCus> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController customer = TextEditingController();
  bool isLoading = false;
  List _listPiutangCus = [];

    @override
  void initState() {
    // TODO: implement initState
    customer = TextEditingController(text: widget.cus_nama);
    _ambilDataPiutang();
    initializeDateFormatting();

    super.initState();
  }

  _ambilDataPiutang() async {
    setState(() {
      isLoading = true;
    });
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/piutang/customer'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "tgl_jth_tempo" : widget.tgl_jatuh_tempo, 
    "dbase" : widget.dbase, "sls_nama" : widget.sls_nama,
    "cus_nama" : widget.cus_nama
    }
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allPiutang =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataPiutangCus> piutangModels = [];
    allPiutang.forEach((element) {
      piutangModels.add(DataPiutangCus(
        nomor: element['Nomor'],
        tanggal: element['Tanggal'],
        total: element['Total']

          ));
    }
    );
    
    setState(() {
      isLoading = false;
      _listPiutangCus = piutangModels;
    });
  }

  String formatAmount(price){
    String priceInText = "";
    int counter = 0;
    for(int i = (price.length - 1);  i >= 0; i--){
        counter++;
        String str = price[i];
        if((counter % 3) != 0 && i !=0){
          priceInText = "$str$priceInText";
        }else if(i == 0 ){
          priceInText = "$str$priceInText";
        
        }else{
          priceInText = ",$str$priceInText";
        }
    }
    return priceInText.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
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
            child: Text("Total Rp ${formatAmount(widget.total)}", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),),
            ),
            SizedBox(height: 50,),
          ]
        ),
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
          
          isLoading ?
          Padding(padding: EdgeInsets.only(top: 150), child:Center(child: CircularProgressIndicator())):
          _listPiutangCus.isEmpty ?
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
            itemCount: _listPiutangCus.length,
            itemBuilder: (BuildContext context, int index) {
              DataPiutangCus utang = _listPiutangCus[index];
              DateTime tanggal = DateFormat('yyyy-MM-dd').parse(utang.tanggal);
              String tanggal_final = DateFormat('yyyy-MM-dd').format(tanggal).toString();
              tanggal_final = DateFormat.yMMMMEEEEd('id').format(DateTime.parse(tanggal_final));

              return
              Padding(padding: EdgeInsets.only(top: 5),
              child:
              ListTile(



                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => 
                    PiutangFP(dbase: widget.dbase, fpd_fp_nomor: utang.nomor, total: utang.total.toInt().toString(),))
                  );

                },
                trailing: 
                FittedBox(
                      fit: BoxFit.fill,
                      child: Row(
                        children: [
                          // button hapus
                          IconButton(
                            onPressed: () {
                              Navigator.push(context,
                                MaterialPageRoute(builder: (context) => 
                                PiutangFP(dbase: widget.dbase, fpd_fp_nomor: utang.nomor, total: utang.total.toInt().toString(),))
                                );
                            },
                            icon: Icon(Icons.arrow_forward_ios_rounded)
                          ),
                        ],
                      ),
                    ),
                
                

                title: Text(utang.nomor, style: TextStyle(fontWeight: FontWeight.bold),),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Padding(padding: EdgeInsets.only(top: 5),
                  child:
                  Text("Tanggal : ${tanggal_final}"),),
                  Padding(padding: EdgeInsets.only(top: 5),
                  child:
                  Text("Total : Rp. ${formatAmount(utang.total.toInt().toString())}",style: TextStyle(fontWeight: FontWeight.bold) ))
                ],),
                

                ));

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
          Container( height: 125, width: MediaQuery.of(context).size.width,
          child: Column(

            children: [
              Text(
              "Data Piutang",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Text(
              "Customer",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: customer,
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