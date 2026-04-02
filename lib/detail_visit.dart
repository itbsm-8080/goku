import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:goku/detail_visit_gambar.dart';
import 'package:goku/form/form_catatan.dart';
import 'package:goku/models/detail_rekap.dart';
import 'package:goku/rekap_visit.dart';
import 'package:location/location.dart' as locationv2;
import 'widgets/cache_tile.dart';
import 'dart:convert';
import 'package:deep_pick/deep_pick.dart';
import 'package:trust_location/trust_location.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'config/app_config.dart';

class DetailVisit extends StatefulWidget {
  DetailVisit(
      {super.key,
      this.id,
      this.customer,
      this.nama,
      this.dbase,
      this.tanggal_dari_mgr});
  int? id;
  String? customer = "Nama Customer";
  final String? nama;
  final String? tanggal_dari_mgr;
  final String? dbase;

  @override
  State<DetailVisit> createState() => _DetailVisitState();
}

class _DetailVisitState extends State<DetailVisit> {
  bool isLoading = true;
  final MapController _mapController = MapController();
  List _detailVisit = [];
  String _address = 'Alamat';
  String _sales = 'Nama Sales';
  String _keperluan = 'Keperluan';
  String _note = 'Catatan';
  double _latitude = 0;
  double _longitude = 0;
  String _tanggal = '2022/01/01';
  String _waktu = '00:00:00';
  String? _catatan;
  String? _tanggal_catatan;
  int? _status_kirim;

  @override
  void initState() {
    // TODO: implement initState

    _ambilData();

    super.initState();
  }

  _ambilData() async {
    final response = await http
        .post(Uri.parse("${AppConfig.baseUrl}/detailvisit"), headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    }, body: {
      "id": widget.id.toString()
    });
    final data = jsonDecode(response.body);
    final latitude = pick(data, 'data', 0, 'latitude').asDoubleOrNull();
    final longitude = pick(data, 'data', 0, 'longitude').asDoubleOrNull();
    final sales = pick(data, 'data', 0, 'user').asStringOrNull();
    final keperluan = pick(data, 'data', 0, 'keperluan').asStringOrNull();
    final note = pick(data, 'data', 0, 'note').asStringOrNull();
    final tanggal = pick(data, 'data', 0, 'tanggal').asStringOrNull();
    final catatan = pick(data, 'data', 0, 'catatan').asStringOrNull();
    final status_kirim = pick(data, 'data', 0, 'status_kirim').asIntOrNull();

    List<Placemark> newPlace =
        await placemarkFromCoordinates(latitude!, longitude!);

    // this is all you need
    Placemark placeMark = newPlace[0];
    String name = placeMark.name.toString();
    String subLocality = placeMark.subLocality.toString();
    String locality = placeMark.locality.toString();
    String administrativeArea = placeMark.administrativeArea.toString();
    String postalCode = placeMark.postalCode.toString();
    String country = placeMark.country.toString();
    String address =
        "$name, $subLocality, $locality, $administrativeArea $postalCode, $country";
    print(address);
    if (!mounted) return;

    initializeDateFormatting();
    DateTime visitDate;

    try {
      // Coba parse langsung (untuk format ISO)
      visitDate = DateTime.parse(tanggal!);
    } catch (e) {
      try {
        // Jika gagal, coba format custom
        visitDate = DateFormat('yyyy-MM-dd HH:mm:ss').parse(tanggal!);
      } catch (e2) {
        // Fallback ke DateTime.now() jika masih gagal
        visitDate = DateTime.now();
        print('Gagal parse tanggal: $tanggal');
      }
    }

    visitDate = visitDate.toLocal();

    String tanggal_second = DateFormat('HH:mm:ss').format(visitDate);
    String tanggal_final = DateFormat.yMMMMEEEEd('id').format(visitDate);
    String tanggal_catatan = DateTime.parse(tanggal!).toString();

    setState(() {
      _mapController.move(LatLng(latitude, longitude), 18);
      _address = address; // update _address
      _latitude = latitude;
      _longitude = longitude;
      _sales = sales!;
      _keperluan = keperluan!;
      _note = note!;
      _tanggal = tanggal_final;
      _waktu = tanggal_second;
      _catatan = catatan;
      _tanggal_catatan = tanggal_catatan;
      _status_kirim = status_kirim;
    });
  }

  Widget displayMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        center: LatLng(_latitude, _latitude),
        zoom: 22.0,
        maxZoom: 30.0,
      ),
      layers: [
        MarkerLayerOptions(
          rotate: true,
          markers: [
            Marker(
              width: 30.0,
              height: 30.0,
              point: LatLng(_latitude, _longitude),
              anchorPos: AnchorPos.align(AnchorAlign.top),
              builder: (ctx) => const Icon(
                Icons.fmd_good,
                color: Colors.redAccent,
                size: 20.0,
              ),
            ),
          ],
        ),
      ],
      children: [
        TileLayerWidget(
          options: TileLayerOptions(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            tileProvider: CachedTileProvider(),
            subdomains: ['a', 'b', 'c'],
            maxZoom: 19,
          ),
        )
      ],
    );
  }

  Future<bool> _onWillPop() async {
    return (await Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => RekapVisit(
                  dbase: widget.dbase,
                  nama: widget.nama,
                  tanggal_dari_mgr: widget.tanggal_dari_mgr),
            ),
            (route) => false)) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;
    return WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          body: Container(
              color: Colors.white,
              child: Stack(children: [
                Container(
                  margin: const EdgeInsets.all(0),
                  height: screenSize.height / 2,
                  child: displayMap(),
                ),
                Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: screenSize.height / 2,
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      margin: const EdgeInsets.only(
                          left: 10, right: 10, bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 5,
                            blurRadius: 7,
                            offset: const Offset(
                                0, 3), // changes position of shadow
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(children: [
                          Text(
                            widget.customer!,
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            _address,
                            style: TextStyle(
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            'Koordinat : ${_latitude.toString()} dan ${_longitude.toString()}',
                            style: TextStyle(fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 30,
                          ),
                          Text(
                            _sales,
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            '$_waktu $_tanggal',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            'Keperluan : $_keperluan',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            'Catatan :',
                            style: TextStyle(
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            _note,
                            style: TextStyle(
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                  ),
                                  onPressed: () async {
                                    final hasil = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => FormCatatan(
                                                id: widget.id,
                                                catatan: _catatan,
                                                tgl_catatan: _tanggal_catatan,
                                                status_kirim: _status_kirim)));
                                    if (hasil == 'done') {
                                      await _ambilData();
                                    }
                                  },
                                  icon: const Icon(Icons.edit),
                                  label: const Padding(
                                    padding: EdgeInsets.all(15.0),
                                    child: Text("Catatan",
                                        style: TextStyle(fontSize: 14)),
                                  )),
                              SizedBox(
                                width: 10,
                              ),
                              ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.lightGreen,
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                DetailVisitGambar(
                                                  id: widget.id,
                                                )));
                                  },
                                  icon: const Icon(Icons.photo_camera),
                                  label: const Padding(
                                    padding: EdgeInsets.all(15.0),
                                    child: Text("Lihat Foto",
                                        style: TextStyle(fontSize: 14)),
                                  )),
                            ],
                          )
                        ]),
                      ),
                    ))
              ])),
        ));
  }
}
