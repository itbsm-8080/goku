import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_config.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class KirimCatatanVisit extends StatefulWidget {
  KirimCatatanVisit({super.key, this.rekap, this.nama});
  List? rekap;
  String? nama;

  @override
  State<KirimCatatanVisit> createState() => _KirimCatatanVisitState();
}

class _KirimCatatanVisitState extends State<KirimCatatanVisit> {
  final TextStyle whiteText = const TextStyle(color: Colors.white);
  TextEditingController _hasil = TextEditingController();
  int? _status;
  bool _isSending = false;

  _prosesData() async {
    final prefs = await SharedPreferences.getInstance();
    final int? status = prefs.getInt("status");

    DateTime tanggal = DateFormat('yyyy-MM-dd').parse(widget.rekap![0]["tanggal"]);
    String tanggal_final = DateFormat.yMMMMEEEEd('id').format(tanggal).toString();

    // Format pesan yang lebih rapi
    StringBuffer pesan = StringBuffer();
    pesan.writeln('📊 LAPORAN VISIT HARIAN');
    pesan.writeln('👤 Sales: ${widget.nama}');
    pesan.writeln('📅 $tanggal_final');
    pesan.writeln();
    pesan.writeln('=' * 35);

    for (var i = 0; i < widget.rekap!.length; i++) {
      pesan.writeln();
      pesan.writeln('${widget.rekap![i]["cus_nama"]}');
      pesan.writeln('${widget.rekap![i]["catatan"]}');

      if (i < widget.rekap!.length - 1) {
        pesan.writeln();
        pesan.writeln('─' * 25);
      }
    }

    pesan.writeln();
    pesan.writeln('=' * 35);
    // pesan.writeln('✅ Laporan dikirim via GokuVisit App');

    setState(() {
      _hasil.text = pesan.toString();
      _status = status;
    });
  }

  @override
  void initState() {
    initializeDateFormatting();
    super.initState();
    _prosesData();
  }

  // ========== SHARE KE WHATSAPP ==========
  _shareToWhatsApp() async {
    if (_isSending) return;

    setState(() {
      _isSending = true;
    });

    try {
      final String message = _hasil.text;
      final encodedMessage = Uri.encodeComponent(message);

      // URL WhatsApp - akan buka contact/group selector
      final url = 'whatsapp://send?text=$encodedMessage';

      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));

        // ✅ Catat status pengiriman di database
        await _catatStatusPengiriman();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Buka WhatsApp dan pilih contact/group tujuan'),
          ),
        );

        // Delay sebelum close
        Future.delayed(Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });

      } else {
        // Fallback ke WhatsApp web
        final webUrl = 'https://wa.me/?text=$encodedMessage';
        await launchUrl(Uri.parse(webUrl));
        await _catatStatusPengiriman();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Buka WhatsApp Web dan pilih contact/group tujuan'),
          ),
        );

        Future.delayed(Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal membuka WhatsApp: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  // ========== SHARE KE MULTIPLE APPS ==========
  _shareWithMultipleOptions() async {
    if (_isSending) return;

    setState(() {
      _isSending = true;
    });

    try {
      await Share.share(
        _hasil.text,
        subject: 'Laporan Visit Harian ${widget.nama}',
      );

      // Catat status pengiriman
      await _catatStatusPengiriman();

      // Tidak auto-close, biarkan user kembali manual

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal berbagi: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  // ========== COPY TO CLIPBOARD ==========
  _copyToClipboard() async {
    try {
      await Clipboard.setData(ClipboardData(text: _hasil.text));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.blue,
          content: Text('Laporan disalin ke clipboard'),
        ),
      );

      // Juga catat status sebagai "telah dikirim"
      await _catatStatusPengiriman();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Gagal menyalin: $e'),
        ),
      );
    }
  }

  // ========== CATAT STATUS PENGIRIMAN ==========
  _catatStatusPengiriman() async {
    try {
      DateTime tanggal = DateFormat('yyyy-MM-dd').parse(widget.rekap![0]["tanggal"]);
      String tanggal_final = DateFormat('yyyy-MM-dd').format(tanggal).toString();
      final sales = widget.nama;

      await http.post(
          Uri.parse('${AppConfig.baseUrl}/ubahkirimvisit'),
          headers: {"Content-Type": "application/x-www-form-urlencoded"},
          body: {"tanggal": tanggal_final, "nama": sales}
      ).timeout(Duration(seconds: 10));

      print('✅ Status pengiriman tercatat di database');

    } catch (e) {
      print('❌ Gagal catat status: $e');
      // Silent fail - tidak tampilkan error ke user
    }
  }

  // ========== CONFIRMATION DIALOG ==========
  _confirmAndShare() {
    if (widget.rekap![0]["status_kirim"] == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Text('Laporan sudah dikirim hari ini'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Kirim Laporan'),
        content: Text('Pilih metode pengiriman laporan visit harian.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _shareToWhatsApp();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('WhatsApp'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBody(context),
          if (_isSending)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Mempersiapkan...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ========== HEADER ==========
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
                "Form Kirim Laporan",
                style: whiteText.copyWith(
                    fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
            ]),
          )
        ],
      ),
    );
  }

  // ========== SHARE OPTIONS ==========
  Widget _buildShareOptions() {
    return Column(
      children: [
        // Button Share ke WhatsApp Specific
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: widget.rekap![0]["status_kirim"] == 1 ? null : _confirmAndShare,
            icon: _isSending
                ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Icon(FontAwesome.whatsapp, size: 20),
            label: _isSending
                ? Text('Mempersiapkan...', style: TextStyle(fontSize: 16))
                : widget.rekap![0]["status_kirim"] == 1
                ? Text('Sudah Dikirim', style: TextStyle(fontSize: 16))
                : Text('Kirim Laporan', style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.rekap![0]["status_kirim"] == 1
                  ? Colors.grey
                  : Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),

        SizedBox(height: 10),

        // Button Share ke Multiple Apps
        // SizedBox(
        //   width: double.infinity,
        //   height: 45,
        //   child: OutlinedButton.icon(
        //     onPressed: widget.rekap![0]["status_kirim"] == 1 ? null : _shareWithMultipleOptions,
        //     icon: Icon(Icons.share, size: 18),
        //     label: Text('Share ke Aplikasi Lain', style: TextStyle(fontSize: 14)),
        //     style: OutlinedButton.styleFrom(
        //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        //     ),
        //   ),
        // ),
        //
        // SizedBox(height: 10),

        // Copy to Clipboard
        SizedBox(
          width: double.infinity,
          height: 45,
          child: OutlinedButton.icon(
            onPressed: _copyToClipboard,
            icon: Icon(Icons.copy, size: 18),
            label: Text('Salin Teks', style: TextStyle(fontSize: 14)),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  // ========== MAIN BODY ==========
  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildHeader(),
            Container(
              padding: EdgeInsets.fromLTRB(15, 20, 15, 0),
              child: Column(children: [
                // Preview Laporan
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.preview, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'Preview Laporan:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Text(
                            _hasil.text,
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Status Info
                if (_status != 99)
                  widget.rekap![0]["status_kirim"] == 1
                      ? Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Laporan sudah dikirim hari ini',
                            style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  )
                      : Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Laporan belum dikirim hari ini',
                            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: 20),

                // Share Options
                if (_status != 99) _buildShareOptions(),

                SizedBox(height: 100),
              ]),
            )
          ],
        ),
      ),
    );
  }
}