import 'package:flutter/material.dart';
import 'package:goku/listpf_marketing.dart';
import 'package:goku/models/listpf_cabang_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'config/app_config.dart';


class ListPF extends StatefulWidget {
  const ListPF({super.key});

  @override
  State<ListPF> createState() => _ListPFState();
}

class _ListPFState extends State<ListPF> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController tgl_awal = TextEditingController();
  TextEditingController tgl_akhir = TextEditingController();
  bool isLoading = false;
  List _listPFbyCabang = [];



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
    DateTime now = DateTime.now();
    DateTime tgl = DateTime(now.year, now.month, 1);
    String tanggal_hr_ini = DateFormat('yyyy-MM-dd').format(now).toString();
    String tanggal_awal_bulan = DateFormat('yyyy-MM-dd').format(tgl).toString();
    tgl_awal = TextEditingController(text: tanggal_awal_bulan);
    tgl_akhir = TextEditingController(text: tanggal_hr_ini);
    _ambilDataListPF();

    // TODO: implement initState
    super.initState();
  }

  _ambilDataListPF() async {
    setState(() {
      isLoading = true;
    });
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/listpf'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "tgl_awal" : tgl_awal.text, "tgl_akhir" : tgl_akhir.text}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allPF =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataListPfCabang> produkFokusModels = [];
    allPF.forEach((element) {
      produkFokusModels.add(DataListPfCabang(
        cabang: element['Cabang'],
        nilai: element['Nilai']
          ));
    }
    );
    
    setState(() {
      isLoading = false;
      _listPFbyCabang = produkFokusModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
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
          _listPFbyCabang.isEmpty ?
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
            itemCount: _listPFbyCabang.length,
            itemBuilder: (BuildContext context, int index) {
              DataListPfCabang PF = _listPFbyCabang[index];

              return
              ListTile(



                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => ListPFMarketing(tgl_awal: tgl_awal.text, tgl_akhir: tgl_akhir.text, cabang: PF.cabang, nilai: PF.nilai.toString(),))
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
                                MaterialPageRoute(builder: (context) => ListPFMarketing(tgl_awal: tgl_awal.text, tgl_akhir: tgl_akhir.text, cabang: PF.cabang, nilai: PF.nilai.toString(),))
                              );
                            },
                            icon: Icon(Icons.arrow_forward_ios_rounded)
                          ),
                        ],
                      ),
                    ),
                
                

                title: Text(PF.cabang, style: TextStyle(fontWeight: FontWeight.bold),),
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
          Container( height: 166, width: MediaQuery.of(context).size.width,
          child: Column(

            children: [
              Text(
              "Penjualan Produk Fokus",
              style: whiteText.copyWith(
                  fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            SizedBox(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                
                Flexible(
                  child:
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                    child:
                    TextField(
                      controller: tgl_awal,
                        decoration: InputDecoration( 
                          
                          suffixIcon: Icon(Icons.calendar_today, color: Colors.blue,), 
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),
                        
                        readOnly: true,  
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            
                              context: context, initialDate: DateTime.now(),
                              firstDate: DateTime(2000), 
                              lastDate: DateTime(2101)
                          );
                          
                          if(pickedDate != null ){
                              String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate); 
                                
                              setState(() {
                                tgl_awal.text = formattedDate;
                              });
                          }else{
                              print("Date is not selected");
                          }
                        },
                    )
                    )
                  ),
                  Flexible(
                  child:
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 5, 20, 0),
                    child:
                    TextField(
                      controller: tgl_akhir,
                        decoration: InputDecoration( 
                          
                          suffixIcon: Icon(Icons.calendar_today, color: Colors.blue,), 
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          filled: true,
                          fillColor: Colors.white

                        ),
                        
                        readOnly: true,  
                        onTap: () async {

                          DateTime? pickedDate = await showDatePicker(
                            
                              context: context, initialDate: DateTime.now(),
                              firstDate: DateTime(2000), 
                              lastDate: DateTime(2101)
                          );
                          
                          if(pickedDate != null ){
                              String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate); 
                                
                              setState(() {
                                tgl_akhir.text = formattedDate;
                              });
                          }else{
                              print("Date is not selected");
                          }
                        },
                    )
                    )
                  ),
              ],
            ),
            SizedBox(height: 10,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: 
                  Padding(padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                    child: SizedBox(width: 100 ,child:  ElevatedButton( 
                      onPressed: () {
                        _ambilDataListPF();
                    }, child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen
                        ),
                    ),
                  ),)
                
                )
              ],
            )
            


          ]),)
        ],
      ),
    );
  }
}