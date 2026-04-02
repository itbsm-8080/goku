import 'package:flutter/material.dart';
import 'package:goku/models/piutang_sls_models.dart';
import 'package:goku/piutang_cus.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'config/app_config.dart';

class PiutangSls extends StatefulWidget {
  PiutangSls({super.key, this.dbase, this.sls_nama, this.tgl_jatuh_tempo, this.total});
  String? dbase;
  String? sls_nama;
  String? tgl_jatuh_tempo;
  String? total;


  @override
  State<PiutangSls> createState() => _PiutangSlsState();
}

class _PiutangSlsState extends State<PiutangSls> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController sls = TextEditingController();
  bool isLoading = false;
  List _listPiutangSls = [];

  @override
  void initState() {
    // TODO: implement initState
    sls = TextEditingController(text: widget.sls_nama);
    _ambilDataPiutang();
    super.initState();
  }

  _ambilDataPiutang() async {
    setState(() {
      isLoading = true;
    });
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/piutang/sales'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "tgl_jth_tempo" : widget.tgl_jatuh_tempo, "dbase" : widget.dbase, "sls_nama" : widget.sls_nama}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allPiutang =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataPiutangSls> piutangModels = [];
    allPiutang.forEach((element) {
      piutangModels.add(DataPiutangSls(
        customer: element['Customer'],
        total: element['Total']

          ));
    }
    );
    
    setState(() {
      isLoading = false;
      _listPiutangSls = piutangModels;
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
          _listPiutangSls.isEmpty ?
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
            itemCount: _listPiutangSls.length,
            itemBuilder: (BuildContext context, int index) {
              DataPiutangSls utang = _listPiutangSls[index];

              return
              ListTile(
                



                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => 
                    PiutangCus(dbase: widget.dbase, tgl_jatuh_tempo: widget.tgl_jatuh_tempo, sls_nama: widget.sls_nama, total: utang.total.toInt().toString(), cus_nama: utang.customer,)
                    )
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
                                PiutangCus(dbase: widget.dbase, tgl_jatuh_tempo: widget.tgl_jatuh_tempo, sls_nama: widget.sls_nama, total: utang.total.toInt().toString(), cus_nama: utang.customer,)
                                )
                                );
                            },
                            icon: Icon(Icons.arrow_forward_ios_rounded)
                          ),
                        ],
                      ),
                    ),
                
                

                title: Text(utang.customer, style: TextStyle(fontWeight: FontWeight.bold),),
                subtitle: Text("Nilai : Rp. ${formatAmount(utang.total.toInt().toString())}",style: TextStyle(fontWeight: FontWeight.bold) ),
                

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
          Container( height: 125, width: MediaQuery.of(context).size.width,
          child: Column(

            children: [
              Text(
              "Data Piutang",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Text(
              "Sales",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: sls,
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