import 'package:flutter/material.dart';
import 'package:goku/models/detail_rekap_gambar.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';

class DetailVisitGambar extends StatefulWidget {
  const DetailVisitGambar({super.key, this.id});

  final int? id;

  @override
  State<DetailVisitGambar> createState() => _DetailVisitGambarState();
}

class _DetailVisitGambarState extends State<DetailVisitGambar> {
  List<DetailRekapGambar> _detailVisit = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilData();
  }

  Future<void> _ambilData() async {
    try {
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/ambilgambar"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"id": widget.id.toString()},
      );

      if (response.statusCode != 200) {
        setState(() => _isLoading = false);
        return;
      }

      List allHistoryRekap =
      (jsonDecode(response.body) as Map<String, dynamic>)['data'];

      List<DetailRekapGambar> historyRekapModels =
      allHistoryRekap.map((e) => DetailRekapGambar.fromJson(e)).toList();

      setState(() {
        _detailVisit = historyRekapModels;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_detailVisit.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("Tidak ada gambar")),
      );
    }

    return Scaffold(
      body: PageView.builder(
        itemCount: _detailVisit.length,
        itemBuilder: (context, index) {
          DetailRekapGambar detail = _detailVisit[index];

          // if (detail.fotoBytes != null) {
          //   // blob
          //   return Image.memory(
          //     detail.fotoBytes!,
          //     fit: BoxFit.contain,
          //     errorBuilder: (context, error, stackTrace) {
          //       return Image.asset('assets/thumb.jpg',
          //           width: 50, height: 50, fit: BoxFit.cover);
          //     },
          //   );
          // } else
          if (detail.fotoPath != null) {
            // path string
            String fullUrl =
               "${AppConfig.baseUrl}/${detail.fotoPath}";
            return Image.network(
              fullUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset('assets/thumb.jpg',
                    width: 50, height: 50, fit: BoxFit.cover);
              },
            );
          } else {
            return Image.asset('assets/thumb.jpg',
                width: 50, height: 50, fit: BoxFit.cover);
          }
        },
      ),
    );
  }
}
