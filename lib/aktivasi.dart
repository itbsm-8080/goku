import 'package:flutter/material.dart';

class Aktivasi extends StatefulWidget {
  const Aktivasi({super.key});

  @override
  State<Aktivasi> createState() => _AktivasiState();
}

class _AktivasiState extends State<Aktivasi> {
  final TextStyle whiteText = TextStyle(color: Colors.white);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
        child: Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(),
          SizedBox(
            height: 20,
          ),
          Card(
              elevation: 4.0,
              color: Colors.white,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                height: 300,
                child: Center(
                    child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.yellow,
                      size: 100,
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    Text(
                      "Akun Anda Belum Diaktivasi",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                      child: Text(
                        "Mohon hubungi nomor WhatsApp dibawah untuk Aktivasi Akun",
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                      child: Text(
                        "+6289505654708",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                )),
              )),
        ],
      ),
    ));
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
                "Akun Belum Aktif",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
            ]),
          )
        ],
      ),
    );
  }
}
