import 'package:flutter/material.dart';
import 'package:goku/listpf_customer.dart';
import 'package:goku/models/listpf_cabang_models.dart';
import 'package:goku/models/listpf_marketing_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'config/app_config.dart';

class ListPFMarketing extends StatefulWidget {
  ListPFMarketing({super.key, this.tgl_awal, this.tgl_akhir, this.cabang, this.nilai});
  String? tgl_awal;
  String? tgl_akhir;
  String? cabang;
  String? nilai;

  @override
  State<ListPFMarketing> createState() => _ListPFMarketingState();
}

class _ListPFMarketingState extends State<ListPFMarketing> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController cabang = TextEditingController();
  bool isLoading = false;
  List _listPFbyMarketing = [];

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
  void initState() {
    // TODO: implement initState
    cabang = TextEditingController(text: widget.cabang);
    _ambilDataListPFMarketing();
    super.initState();
  }

  _ambilDataListPFMarketing() async {
    setState(() {
      isLoading = true;
    });
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/listpf/cabang'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "tgl_awal" : widget.tgl_awal, "tgl_akhir" : widget.tgl_akhir, "cabang": widget.cabang}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allPF =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataListPfMarketing> produkFokusModels = [];
    allPF.forEach((element) {
      produkFokusModels.add(DataListPfMarketing(
        marketing: element['Marketing'],
        nilai: element['Nilai']
          ));
    }
    );
    
    setState(() {
      isLoading = false;
      _listPFbyMarketing = produkFokusModels;
    });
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
            child: Text("Total Rp ${formatAmount(widget.nilai)}", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),),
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
          _listPFbyMarketing.isEmpty ?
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
            itemCount: _listPFbyMarketing.length,
            itemBuilder: (BuildContext context, int index) {
              DataListPfMarketing PF = _listPFbyMarketing[index];

              return
              ListTile(



                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => 
                    ListPFCustomer(tgl_awal: widget.tgl_awal, tgl_akhir: widget.tgl_akhir, cabang: widget.cabang, mkt_nama: PF.marketing, nilai: PF.nilai.toString(),)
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
                                ListPFCustomer(tgl_awal: widget.tgl_awal, tgl_akhir: widget.tgl_akhir, cabang: widget.cabang, mkt_nama: PF.marketing, nilai: PF.nilai.toString())
                                ),);
                            },
                            icon: Icon(Icons.arrow_forward_ios_rounded)
                          ),
                        ],
                      ),
                    ),
                
                

                title: Text(PF.marketing, style: TextStyle(fontWeight: FontWeight.bold),),
                subtitle: Text("Nilai : Rp. ${formatAmount(PF.nilai.toString())}",style: TextStyle(fontWeight: FontWeight.bold) ),
                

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
              "Penjualan Produk Fokus",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Text(
              "Cabang",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child:
            TextField(
              readOnly: true,
              controller: cabang,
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