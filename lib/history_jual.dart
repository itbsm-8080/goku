import 'package:flutter/material.dart';
import 'package:goku/history_jual_sales.dart';
import 'package:goku/models/history_jual_cabang_models.dart';
import 'package:goku/piutang_sls.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config/app_config.dart';


class HistoryJual extends StatefulWidget {
  HistoryJual({super.key, this.dbase});
  String? dbase;

  @override
  State<HistoryJual> createState() => _HistoryJualState();
}

class _HistoryJualState extends State<HistoryJual> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  TextEditingController tgl_awal = TextEditingController();
  TextEditingController tgl_akhir = TextEditingController();
  bool isLoading = false;
  List _listHistoryJual = [];

  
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
    _ambilDataHistoryJual();

    // TODO: implement initState
    super.initState();
  }

  _ambilDataHistoryJual() async {
    setState(() {
      isLoading = true;
    });
    print("LOGNYA ADA DISINI===");
    print(widget.dbase);
    var response =
    await http.post(Uri.parse('${AppConfig.baseUrl}/history_jual'),
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: { "dbase": widget.dbase, "tgl_awal" : tgl_awal.text, "tgl_akhir" : tgl_akhir.text}
    );
    if (response.statusCode != 200) {
      return [];
    }

    List allHistoryJual =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataHistoryJualCabang> historyJualModels = [];
    allHistoryJual.forEach((element) {
      historyJualModels.add(DataHistoryJualCabang(
          salesman: element['salesman'],
          total: element['Total']
        
          ));
    }
    );
    
    setState(() {
      isLoading = false;
      _listHistoryJual = historyJualModels;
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
          _listHistoryJual.isEmpty ?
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
            itemCount: _listHistoryJual.length,
            itemBuilder: (BuildContext context, int index) {
              DataHistoryJualCabang history = _listHistoryJual[index];

              return
              ListTile(



                onTap: () {
                  Navigator.push(context,
                    MaterialPageRoute(builder: (context) => 
                    HistoryJualSales(dbase: widget.dbase, tgl_awal: tgl_awal.text,tgl_akhir: tgl_akhir.text, salesman: history.salesman, total: history.total.toInt().toString(),)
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
                                HistoryJualSales(dbase: widget.dbase, tgl_awal: tgl_awal.text,tgl_akhir: tgl_akhir.text, salesman: history.salesman, total: history.total.toInt().toString(),)
                                
                                )
                              );
                            },
                            icon: Icon(Icons.arrow_forward_ios_rounded)
                          ),
                        ],
                      ),
                    ),
                
                

                title: Text(history.salesman, style: TextStyle(fontWeight: FontWeight.bold),),
                subtitle: Text("Nilai : Rp. ${formatAmount(history.total.toInt().toString())}",style: TextStyle(fontWeight: FontWeight.bold) ),
                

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
              "History Jual",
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
                    padding: const EdgeInsets.fromLTRB(20, 5, 5, 0),
                    child:
                    TextField(
                      controller: tgl_awal,
                        decoration: InputDecoration( 
                          
                          suffixIcon: Icon(Icons.calendar_today, color: Colors.blue[800],),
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
                    padding: const EdgeInsets.fromLTRB(5, 5, 20, 0),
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
                        _ambilDataHistoryJual();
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