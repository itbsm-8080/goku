import 'package:flutter/material.dart';
import 'package:goku/models/capaian_sales_models.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'config/app_config.dart';

class CapaianSalesPimpinan extends StatefulWidget {
  CapaianSalesPimpinan({super.key, this.dbase});
  String? dbase;

  @override
  State<CapaianSalesPimpinan> createState() => _CapaianSalesPimpinanState();
}

class _CapaianSalesPimpinanState extends State<CapaianSalesPimpinan> {
  final TextStyle whiteText = TextStyle(color: Colors.white);
  String? _selectedPeriode;
  String? _selectedTahun;
  TextEditingController editingController = TextEditingController();
  bool isLoading = false;
  String? _selectedCabang;
  String? _dbase;
  String? _total = '0';
  String? _target = '0';
  String? _persentase = '0';

  List _listCapaianSales = [];
  List _listCabang = [];

  @override
  void initState() {
    _ambilCabang();
    super.initState();
  }

  _ambilCabang() async {
    var response =
        await http.get(Uri.parse('${AppConfig.baseUrl}/cabang'));
    if (response.statusCode != 200) {
      AlertDialog hapus = AlertDialog(
        title: Text("Perhatian"),
        content: Container(
          height: 100,
          child: Column(
            children: [Text("Koneksi Internet Cabang sedang bermasalah")],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Ok")),
        ],
      );
      showDialog(context: context, builder: (context) => hapus);
    }

    List cabangModels =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'];

    setState(() {
      _listCabang = cabangModels;
    });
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

  _cariDataMarketing(periode, tahun) async {
    setState(() {
      isLoading = true;
    });
    var response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/pencapaian_sales'),
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "periode": periode,
          "tahun": tahun,
          "dbase": _dbase,
        });
    if (response.statusCode != 200) {
      return [];
    }

    List allPF = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
    List<DataCapaianSales> laporanModels = [];
    allPF.forEach((element) {
      laporanModels.add(DataCapaianSales(
          salesman: element['Salesman'],
          total: element['Total'],
          target: element['Target'],
          persentase: element['persentase']));
    });

    int total = 0;
    int target = 0;

    for (var i = 0; i < allPF.length; i++) {
      total += int.tryParse(allPF[i]["Total"].toString()) ?? 0;
      target += int.tryParse(allPF[i]["Target"].toString()) ?? 0;
    }
    final total_capaian = total;
    final total_target = target;
    final persentase = total / target * 100;

    setState(() {
      _listCapaianSales = laporanModels;
      _total = formatAmount(total_capaian.toString());
      _target = formatAmount(total_target.toString());
      _persentase = persentase.toStringAsFixed(2);
      isLoading = false;
    });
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
                child: Text(
                  " Total Rp ${_total!} | Target Rp ${_target!} | Persentase ${_persentase!}%",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(
                height: 50,
              ),
            ]),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          isLoading
              ? Padding(
                  padding: EdgeInsets.only(top: 150),
                  child: Center(child: CircularProgressIndicator()))
              : _listCapaianSales.isEmpty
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
                          itemCount: _listCapaianSales.length,
                          itemBuilder: (BuildContext context, int index) {
                            DataCapaianSales sales = _listCapaianSales[index];

                            return ListTile(
                              onTap: () {
                                // Navigator.push(context,
                                //   MaterialPageRoute(builder: (context) => RencanaKunjunganDetail(nama: widget.nama, dbase: widget.dbase, cabang: widget.cabang, mk_id: rencana.mkId.toString(), mk_nama: rencana.mkNama,))
                                // );
                              },
                              title: Text(
                                sales.salesman,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Target : Rp. ${formatAmount(sales.target.toString())}")),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Total : Rp. ${formatAmount(sales.total.toInt().toString())}")),
                                  Padding(
                                      padding: EdgeInsets.only(top: 5),
                                      child: Text(
                                          "Persentase : ${sales.persentase.toStringAsFixed(2)} %")),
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
            height: 227,
            width: MediaQuery.of(context).size.width,
            child: Column(children: [
              Text(
                "Capaian Sales Pimpinan",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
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
                    'Pilih Cabang',
                    style: TextStyle(fontSize: 14),
                  ),
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.blue,
                  ),
                  iconSize: 30,
                  buttonHeight: 60,
                  buttonPadding: const EdgeInsets.only(left: 20, right: 10),
                  dropdownDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  items: _listCabang
                      .map((item) => DropdownMenuItem<String>(
                            value: item['cabang'],
                            child: Text(
                              item['cabang'],
                              style: const TextStyle(
                                fontSize: 14,
                              ),
                            ),
                          ))
                      .toList(),
                  validator: (value) {
                    if (value == null) {
                      return 'Silahkan Pilih Cabang';
                    }
                  },
                  onChanged: (value) {
                    setState(() {
                      _selectedCabang = value;
                      final a = _listCabang
                          .where((element) => element['cabang'] == value)
                          .toList();
                      _dbase = a.elementAt(0)['dbase'];
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 5, 0, 0),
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
                        buttonPadding:
                            const EdgeInsets.only(left: 20, right: 10),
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
                          _cariDataMarketing(_selectedPeriode, _selectedTahun);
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
