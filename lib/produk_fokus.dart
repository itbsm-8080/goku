import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:goku/models/pf_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';

class ProdukFokus extends StatefulWidget {
  const ProdukFokus({super.key});

  @override
  State<ProdukFokus> createState() => _ProdukFokusState();
}

class _ProdukFokusState extends State<ProdukFokus> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  String? _selectedPeriode;
  String? _selectedTahun;
  TextEditingController editingController = TextEditingController();
  bool isLoading = false;

  List _listProdukFokus = [];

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

  _validasiCari(periode, tahun) async {
    if (periode == '' || tahun == '') {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.red,
        content: Text('Mohon Isi Formulir dengan Lengkap !'),
      ));
    } else {
      _cariDataPF(periode, tahun);
    }
  }

  _cariDataPF(periode, tahun) async {
    setState(() {
      isLoading = true;
    });
    var response =
        await http.post(Uri.parse('${AppConfig.baseUrl}/pf'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "periode": periode,
      "tahun": tahun
    });
    if (response.statusCode != 200) {
      return [];
    }

    List allPF = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataPf> produkFokusModels = [];
    allPF.forEach((element) {
      produkFokusModels.add(DataPf(
          grupPf: element['GrupPf'],
          hna: element['HNA'],
          nama: element['Nama']));
    });

    setState(() {
      isLoading = false;
      _listProdukFokus = produkFokusModels;
    });
  }

  _cariDataPFTampil(periode, tahun, nama) async {
    setState(() {
      isLoading = true;
    });
    var response = await http
        .post(Uri.parse('${AppConfig.baseUrl}/pf/cari'), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "periode": periode,
      "tahun": tahun,
      "nama": nama
    });
    if (response.statusCode != 200) {
      return [];
    }

    List allPF = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataPf> produkFokusModels = [];
    allPF.forEach((element) {
      produkFokusModels.add(DataPf(
          grupPf: element['GrupPf'],
          hna: element['HNA'],
          nama: element['Nama']));
    });

    setState(() {
      _listProdukFokus = produkFokusModels;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          Row(children: [
            Visibility(
                visible: _selectedPeriode != null && _selectedTahun != null
                    ? true
                    : false,
                child: Flexible(
                    child: Padding(
                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                  child: TextField(
                      controller: editingController,
                      cursorColor: Color(0xff4b260c),
                      onChanged: (value) {
                        // print(editingController.text);
                        setState(() {
                          _cariDataPFTampil(_selectedPeriode, _selectedTahun,
                              editingController.text);
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Cari',
                        suffixIcon: Icon(Icons.search),
                        suffixIconColor: Color(0xff4b260c),
                      )),
                )))
          ]),
          isLoading
              ? Padding(
                  padding: EdgeInsets.only(top: 150),
                  child: Center(child: CircularProgressIndicator()))
              : _listProdukFokus.isEmpty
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
                          itemCount: _listProdukFokus.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataPf PF = _listProdukFokus[index];

                            return ListTile(
                              onTap: () {
                                // Navigator.push(context,
                                //   MaterialPageRoute(builder: (context) => RencanaKunjunganDetail(nama: widget.nama, dbase: widget.dbase, cabang: widget.cabang, mk_id: rencana.mkId.toString(), mk_nama: rencana.mkNama,))
                                // );
                              },
                              title: Text(
                                "${PF.grupPf}",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text("Nama : ${PF.nama}")),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "HNA : ${formatAmount(PF.hna.toString())}")),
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
                "Produk Fokus",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
                    child: DropdownButtonFormField2(
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      isExpanded: true,
                      hint: const Text(
                        'Pilih Periode',
                        style: TextStyle(fontSize: 14),
                      ),
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: Colors.blue,
                      ),
                      iconSize: 30,
                      buttonHeight: 60,
                      buttonPadding: const EdgeInsets.only(left: 5, right: 5),
                      dropdownDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      items: PeriodeItems,
                      onChanged: (value) {
                        setState(() {
                          _selectedPeriode = value;
                        });
                      },
                    ),
                  )),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 5, 20, 0),
                      // child: SizedBox(
                      child: DropdownButtonFormField2(
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        isExpanded: true,
                        hint: const Text(
                          'Pilih Tahun',
                          style: TextStyle(fontSize: 14),
                        ),
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.blue,
                        ),
                        iconSize: 30,
                        buttonHeight: 60,
                        buttonPadding: const EdgeInsets.only(left: 5, right: 5),
                        dropdownDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        items: ThnItems,
                        onChanged: (value) {
                          setState(() {
                            _selectedTahun = value;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                      child: Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                    child: SizedBox(
                      width: 100,
                      child: ElevatedButton(
                        onPressed: () {
                          _cariDataPF(_selectedPeriode, _selectedTahun);
                        },
                        child: Text('Cari'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightGreen),
                      ),
                    ),
                  ))
                ],
              )
            ]),
          )
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> get PeriodeItems {
    List<DropdownMenuItem<String>> menuItems = [
      DropdownMenuItem(child: Text("Januari"), value: "1"),
      DropdownMenuItem(child: Text("Februari"), value: "2"),
      DropdownMenuItem(child: Text("Maret"), value: "3"),
      DropdownMenuItem(child: Text("April"), value: "4"),
      DropdownMenuItem(child: Text("Mei"), value: "5"),
      DropdownMenuItem(child: Text("Juni"), value: "6"),
      DropdownMenuItem(child: Text("Juli"), value: "7"),
      DropdownMenuItem(child: Text("Agustus"), value: "8"),
      DropdownMenuItem(child: Text("September"), value: "9"),
      DropdownMenuItem(child: Text("Oktober"), value: "10"),
      DropdownMenuItem(child: Text("November"), value: "11"),
      DropdownMenuItem(child: Text("Desember"), value: "12"),
    ];
    return menuItems;
  }

  List<DropdownMenuItem<String>> get ThnItems {
    int currentYear = DateTime.now().year;
    int startYear = 2000;

    return List.generate(
      (currentYear - startYear + 1),
          (index) {
        String year = (currentYear - index).toString();
        return DropdownMenuItem(
          value: year,
          child: Text(year),
        );
      },
    );
  }
}
