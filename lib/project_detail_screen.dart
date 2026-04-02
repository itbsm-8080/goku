import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config/app_config.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String pjNomor;
  final String customerNama;

  const ProjectDetailScreen({
    super.key,
    required this.pjNomor,
    required this.customerNama,
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  final Color _primaryColor = Colors.blue[800]!;
  final Color _accentColor = Color(0xFF0EA5E9);
  final Color _successColor = Color(0xFF10B981);
  final Color _backgroundColor = Colors.white;
  final Color _surfaceColor = Color(0xFFF8FAFD);
  final Color _textPrimary = Color(0xFF111827);
  final Color _textSecondary = Color(0xFF6B7280);
  final Color _textTertiary = Color(0xFF9CA3AF);

  List<KunjunganDetail> _kunjunganList = [];
  bool _isLoading = true;
  int _selectedImageIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadKunjunganDetails();
  }

  Future<void> _loadKunjunganDetails() async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/kunjungan'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "pj_nomor": widget.pjNomor,
        }),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _kunjunganList = (result['data'] as List)
                .map((item) => KunjunganDetail.fromJson(item))
                .toList();
            _isLoading = false;
          });
        } else {
          throw Exception(result['message']);
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading kunjungan: $e');
      _showSnackBar('Gagal memuat detail kunjungan', Colors.red);
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showImageDialog(String imagePath, int index) {
    setState(() {
      _selectedImageIndex = index;
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          insetPadding: EdgeInsets.zero,
          child: GestureDetector(
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _selectedImageIndex = -1;
              });
            },
            child: Stack(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.5,
                    maxScale: 4,
                    child: Center(
                      child: Image.network(
                        '${AppConfig.baseUrl}/$imagePath',
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                              color: Colors.white,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error_outline, color: Colors.white70, size: 40),
                                SizedBox(height: 8),
                                Text(
                                  'Gagal memuat gambar',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 20,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _selectedImageIndex = -1;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 20),
                    ),
                  ),
                ),
                // Navigation arrows if multiple images
                if (_kunjunganList.length > 1)
                  Positioned(
                    left: 20,
                    top: MediaQuery.of(context).size.height / 2 - 20,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _showImageDialog(
                          _kunjunganList[(_selectedImageIndex - 1 + _kunjunganList.length) % _kunjunganList.length]
                              .foto!,
                          (_selectedImageIndex - 1 + _kunjunganList.length) % _kunjunganList.length,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.chevron_left, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                if (_kunjunganList.length > 1)
                  Positioned(
                    right: 20,
                    top: MediaQuery.of(context).size.height / 2 - 20,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _showImageDialog(
                          _kunjunganList[(_selectedImageIndex + 1) % _kunjunganList.length].foto!,
                          (_selectedImageIndex + 1) % _kunjunganList.length,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.chevron_right, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _kunjunganList.isEmpty
                ? _buildEmptyState()
                : _buildKunjunganList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_primaryColor, _primaryColor.withOpacity(0.9)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.arrow_back, color: Colors.white, size: 18),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Detail Kunjungan",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          widget.pjNomor,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.85),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_kunjunganList.length}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 14, color: Colors.white.withOpacity(0.9)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customer',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            widget.customerNama,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKunjunganList() {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(0, 0, 0, 16),
      itemCount: _kunjunganList.length,
      itemBuilder: (context, index) {
        final kunjungan = _kunjunganList[index];
        return _buildKunjunganItem(kunjungan, index);
      },
    );
  }

  Widget _buildKunjunganItem(KunjunganDetail kunjungan, int index) {
    return Container(
      margin: EdgeInsets.fromLTRB(16, index == 0 ? 16 : 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tanggal dan waktu
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: _primaryColor),
                    SizedBox(width: 6),
                    Text(
                      kunjungan.tanggalFormat,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, size: 12, color: _successColor),
                    SizedBox(width: 6),
                    Text(
                      kunjungan.jam,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _successColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          // Foto (jika ada)
          if (kunjungan.foto != null && kunjungan.foto!.isNotEmpty)
            GestureDetector(
              onTap: () {
                _showImageDialog(kunjungan.foto!, index);
              },
              child: Container(
                height: 140,
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(
                      '${AppConfig.baseUrl}/${kunjungan.foto!}',
                    ),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.zoom_in,
                          size: 16,
                          color: _primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Informasi detail (TANPA BORDER)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Produk
              if (kunjungan.groupProduk != null && kunjungan.groupProduk!.isNotEmpty)
                _buildInfoRow(
                  icon: Icons.category_outlined,
                  label: 'Group Produk',
                  value: kunjungan.groupProduk!,
                  isHighlighted: true,
                ),

              // Note
              if (kunjungan.note != null && kunjungan.note!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: _buildInfoRow(
                    icon: Icons.note_outlined,
                    label: 'Catatan Kunjungan',
                    value: kunjungan.note!,
                  ),
                ),

              // Catatan Tambahan
              if (kunjungan.catatan != null && kunjungan.catatan!.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: _buildInfoRow(
                    icon: Icons.edit_note_outlined,
                    label: 'Catatan Tambahan',
                    value: kunjungan.catatan!,
                    iconColor: Color(0xFFF59E0B),
                  ),
                ),

              // Jarak
              // if (kunjungan.jarak != null && kunjungan.jarak! > 0)
              //   Padding(
              //     padding: EdgeInsets.only(top: 12),
              //     child: Row(
              //       children: [
              //         Container(
              //           padding: EdgeInsets.all(6),
              //           decoration: BoxDecoration(
              //             color: Color(0xFFF0F9FF),
              //             borderRadius: BorderRadius.circular(8),
              //           ),
              //           child: Icon(Icons.directions_walk, size: 12, color: _accentColor),
              //         ),
              //         SizedBox(width: 8),
              //         Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Text(
              //               'Jarak Tempuh',
              //               style: TextStyle(
              //                 fontSize: 10,
              //                 color: _textTertiary,
              //                 fontWeight: FontWeight.w500,
              //               ),
              //             ),
              //             SizedBox(height: 2),
              //             Text(
              //               '${kunjungan.jarak} meter',
              //               style: TextStyle(
              //                 fontSize: 12,
              //                 color: _textPrimary,
              //                 fontWeight: FontWeight.w600,
              //               ),
              //             ),
              //           ],
              //         ),
              //       ],
              //     ),
              //   ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isHighlighted = false,
    Color? iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isHighlighted
                    ? _primaryColor.withOpacity(0.1)
                    : _surfaceColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 14,
                color: iconColor ?? (isHighlighted ? _primaryColor : _textSecondary),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      color: isHighlighted ? _primaryColor : _textTertiary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      color: _textPrimary,
                      fontWeight: isHighlighted ? FontWeight.w500 : FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _surfaceColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: _primaryColor,
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Memuat kunjungan...',
            style: TextStyle(
              fontSize: 14,
              color: _textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Mohon tunggu sebentar',
            style: TextStyle(
              fontSize: 11,
              color: _textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Icon(
                  Icons.location_off_outlined,
                  size: 36,
                  color: _textTertiary,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Belum ada kunjungan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Project ini belum memiliki data kunjungan',
                style: TextStyle(
                  fontSize: 12,
                  color: _textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KunjunganDetail {
  final int id;
  final String tanggalFormat;
  final String jam;
  final String? groupProduk;
  final String? note;
  final String? catatan;
  final int? jarak;
  final String? foto;

  KunjunganDetail({
    required this.id,
    required this.tanggalFormat,
    required this.jam,
    this.groupProduk,
    this.note,
    this.catatan,
    this.jarak,
    this.foto,
  });

  factory KunjunganDetail.fromJson(Map<String, dynamic> json) {
    return KunjunganDetail(
      id: json['id'] ?? 0,
      tanggalFormat: json['tanggal_format'] ?? '',
      jam: json['jam'] ?? '',
      groupProduk: json['keperluan'],
      note: json['note'],
      catatan: json['catatan'],
      jarak: json['jarak'],
      foto: json['foto2'],
    );
  }
}