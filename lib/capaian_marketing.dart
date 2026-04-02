import 'package:flutter/material.dart';
import 'package:goku/capaian_marketing_mkt.dart';
import 'package:goku/models/pencapaian_marketing_models.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';
import 'dart:convert';
import 'config/app_config.dart';

class CapaianMarketing extends StatefulWidget {
  const CapaianMarketing({super.key});

  @override
  State<CapaianMarketing> createState() => _CapaianMarketingState();
}

class _CapaianMarketingState extends State<CapaianMarketing> {
  final Color _primaryColor = Colors.blue[800]!;
  final Color _accentColor = Colors.blue[700]!;
  final Color _backgroundColor = Color(0xFFF8FAFD);
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF2D3748);
  final Color _textSecondary = Color(0xFF718096);
  final Color _successColor = Color(0xFF48BB78);
  final Color _warningColor = Color(0xFFED8936);
  final Color _errorColor = Color(0xFFF56565);
  final Color _infoColor = Color(0xFF4299E1);

  String? _selectedPeriode;
  String? _selectedTahun;
  bool isLoading = false;
  bool _isByMarketing = true;

  List<DataCapaianMarketing> _listCapaianMarketing = [];
  List<DataCapaianCabang> _listCapaianCabang = [];

  double _totalTarget = 0.0;
  double _totalRealisasi = 0.0;

  String formatAmount(price) {
    if (price == null || price.isEmpty) return "0";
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

  String formatSmartAmount(double amount) {
    if (amount >= 1000000000) {
      double valueInB = amount / 1000000000;
      return valueInB == valueInB.truncateToDouble()
          ? '${valueInB.toInt()}B'
          : '${valueInB.toStringAsFixed(1)}B';
    } else if (amount >= 1000000) {
      double valueInM = amount / 1000000;
      return valueInM == valueInM.truncateToDouble()
          ? '${valueInM.toInt()}M'
          : '${valueInM.toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    } else {
      return formatAmount(amount.toStringAsFixed(0));
    }
  }

  void _calculateTotals() {
    double totalTarget = 0.0;
    double totalRealisasi = 0.0;

    if (_isByMarketing) {
      for (var item in _listCapaianMarketing) {
        totalTarget += item.target ?? 0;
        totalRealisasi += item.realisasi ?? 0;
      }
    } else {
      for (var item in _listCapaianCabang) {
        totalTarget += item.target ?? 0;
        totalRealisasi += item.realisasi ?? 0;
      }
    }

    setState(() {
      _totalTarget = totalTarget;
      _totalRealisasi = totalRealisasi;
    });
  }

  Future<void> _cariDataMarketing() async {
    if (_selectedPeriode == null || _selectedTahun == null) {
      _showSnackBar('Pilih periode dan tahun terlebih dahulu', _warningColor);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String endpoint = _isByMarketing
          ? '${AppConfig.baseUrl}/pencapaian_marketing'
          : '${AppConfig.baseUrl}/pencapaian_marketing_by_cabang';

      var response = await http.post(
        Uri.parse(endpoint),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "periode": _selectedPeriode,
          "tahun": _selectedTahun,
        },
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['data'] != null) {
          if (_isByMarketing) {
            List<DataCapaianMarketing> dataList = [];
            List allData = result['data'];
            allData.forEach((element) {
              dataList.add(DataCapaianMarketing(
                nama: element['Nama'] ?? '',
                marketing: element['marketing'] ?? '',
                target: element['target'] == null
                    ? 0
                    : element['target'].toDouble(),
                realisasi: element['Realisasi'] == null
                    ? 0
                    : element['Realisasi'].toDouble(),
                persentase: element['persentase'] == null
                    ? 0
                    : element['persentase'].toDouble(),
              ));
            });
            setState(() {
              _listCapaianMarketing = dataList;
              _listCapaianCabang = [];
            });
          } else {
            List<DataCapaianCabang> dataList = [];
            List allData = result['data'];
            allData.forEach((element) {
              dataList.add(DataCapaianCabang(
                cabang: element['cabang'] ?? '',
                jumlahMarketing: element['jumlah_marketing'] ?? 0,
                target: element['total_target'] == null
                    ? 0
                    : element['total_target'].toDouble(),
                realisasi: element['total_realisasi'] == null
                    ? 0
                    : element['total_realisasi'].toDouble(),
                persentase: element['persentase'] == null
                    ? 0
                    : element['persentase'].toDouble(),
              ));
            });
            setState(() {
              _listCapaianCabang = dataList;
              _listCapaianMarketing = [];
            });
          }
          _calculateTotals();
        } else {
          _showSnackBar('Tidak ada data ditemukan', _warningColor);
          setState(() {
            _listCapaianMarketing = [];
            _listCapaianCabang = [];
          });
        }
      } else {
        _showSnackBar('Gagal terhubung ke server', _errorColor);
      }
    } catch (e) {
      _showSnackBar('Error: $e', _errorColor);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showDetailDialog(String title, double amount) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _infoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.info_outline, color: _infoColor, size: 24),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Detail $title",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildDetailRow("Format Singkat", "Rp${formatSmartAmount(amount)}"),
                    SizedBox(height: 8),
                    _buildDetailRow("Format Lengkap", "Rp${formatAmount(amount.toStringAsFixed(0))}"),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("TUTUP"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: _textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            size: 16,
            color: _isByMarketing ? _primaryColor : _textSecondary,
          ),
          SizedBox(width: 8),
          Text(
            'By Marketing',
            style: TextStyle(
              fontSize: 12,
              fontWeight: _isByMarketing ? FontWeight.bold : FontWeight.normal,
              color: _isByMarketing ? _primaryColor : _textSecondary,
            ),
          ),
          SizedBox(width: 12),
          Switch(
            value: !_isByMarketing,
            onChanged: (value) {
              setState(() {
                _isByMarketing = !value;
                _listCapaianMarketing = [];
                _listCapaianCabang = [];
                _totalTarget = 0.0;
                _totalRealisasi = 0.0;
              });
            },
            activeColor: _primaryColor,
            activeTrackColor: _primaryColor.withOpacity(0.3),
            inactiveTrackColor: _textSecondary.withOpacity(0.3),
            inactiveThumbColor: _textSecondary,
          ),
          SizedBox(width: 8),
          Text(
            'By Cabang',
            style: TextStyle(
              fontSize: 12,
              fontWeight: !_isByMarketing ? FontWeight.bold : FontWeight.normal,
              color: !_isByMarketing ? _primaryColor : _textSecondary,
            ),
          ),
          SizedBox(width: 8),
          Icon(
            Icons.business,
            size: 16,
            color: !_isByMarketing ? _primaryColor : _textSecondary,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          _buildFixedHeader(),

          _buildFilterSection(),

          Expanded(
            child: isLoading
                ? _buildLoadingState()
                : _isByMarketing
                ? _listCapaianMarketing.isEmpty
                ? _buildEmptyState()
                : _buildMarketingList()
                : _listCapaianCabang.isEmpty
                ? _buildEmptyState()
                : _buildCabangList(),
          ),

          if ((_listCapaianMarketing.isNotEmpty || _listCapaianCabang.isNotEmpty) &&
              !isLoading)
            _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildFixedHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryColor, _accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _isByMarketing ? Icons.person : Icons.business,
                color: Colors.white,
                size: 18,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Capaian Marketing",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      margin: EdgeInsets.all(10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Periode',
                      style: TextStyle(
                        fontSize: 11,
                        color: _textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Container(
                      height: 40,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: _backgroundColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton2<String>(
                          value: _selectedPeriode,
                          items: PeriodeItems,
                          onChanged: (value) {
                            setState(() {
                              _selectedPeriode = value;
                            });
                          },
                          isExpanded: true,
                          hint: Text(
                            'Pilih Periode',
                            style: TextStyle(fontSize: 12, color: _textSecondary),
                          ),
                          buttonHeight: 40,
                          buttonPadding: EdgeInsets.only(left: 10, right: 10),
                          dropdownMaxHeight: 200,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tahun',
                      style: TextStyle(
                        fontSize: 11,
                        color: _textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Container(
                      height: 40,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: _backgroundColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton2<String>(
                          value: _selectedTahun,
                          items: ThnItems,
                          onChanged: (value) {
                            setState(() {
                              _selectedTahun = value;
                            });
                          },
                          isExpanded: true,
                          hint: Text(
                            'Pilih Tahun',
                            style: TextStyle(fontSize: 12, color: _textSecondary),
                          ),
                          buttonHeight: 40,
                          buttonPadding: EdgeInsets.only(left: 10, right: 10),
                          dropdownMaxHeight: 200,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: _backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton2<String>(
                      value: _isByMarketing ? "marketing" : "cabang",
                      items: [
                        DropdownMenuItem(
                          value: "marketing",
                          child: Row(
                            children: [
                              Icon(Icons.person, size: 16, color: _primaryColor),
                              SizedBox(width: 8),
                              Text(
                                'By Marketing',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: "cabang",
                          child: Row(
                            children: [
                              Icon(Icons.business, size: 16, color: Colors.orange),
                              SizedBox(width: 8),
                              Text(
                                'By Cabang',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _isByMarketing = value == "marketing";
                          _listCapaianMarketing = [];
                          _listCapaianCabang = [];
                          _totalTarget = 0.0;
                          _totalRealisasi = 0.0;
                        });
                      },
                      isExpanded: true,
                      buttonHeight: 40,
                      buttonPadding: EdgeInsets.only(left: 12, right: 10),
                      dropdownMaxHeight: 200,
                      dropdownDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: _textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Container(
                width: 120,
                child: ElevatedButton.icon(
                  onPressed: _cariDataMarketing,
                  icon: Icon(Icons.search, size: 16, color: Colors.white),
                  label: Text(
                    'CARI DATA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMarketingList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      itemCount: _listCapaianMarketing.length,
      itemBuilder: (context, index) {
        DataCapaianMarketing marketing = _listCapaianMarketing[index];
        double persentase = marketing.persentase ?? 0;

        Color percentColor;
        if (persentase >= 100) {
          percentColor = _successColor;
        } else if (persentase >= 70) {
          percentColor = _warningColor;
        } else {
          percentColor = _errorColor;
        }

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CapaianMarketingByMkt(
                      periode: _selectedPeriode,
                      tahun: _selectedTahun,
                      mkt_kode: marketing.marketing,
                      mkt_nama: marketing.nama,
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(Icons.person, size: 18, color: _primaryColor),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                marketing.nama,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: _textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2),
                              Text(
                                marketing.marketing,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: percentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${persentase.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: percentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _backgroundColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Target',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: _textSecondary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Rp${formatAmount((marketing.target ?? 0).toStringAsFixed(0))}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            margin: EdgeInsets.symmetric(horizontal: 8),
                            color: Colors.grey.shade300,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Realisasi',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: _textSecondary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Rp${formatAmount((marketing.realisasi ?? 0).toStringAsFixed(0))}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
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
          ),
        );
      },
    );
  }

  Widget _buildCabangList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      itemCount: _listCapaianCabang.length,
      itemBuilder: (context, index) {
        DataCapaianCabang cabang = _listCapaianCabang[index];
        double persentase = cabang.persentase ?? 0;

        Color percentColor;
        if (persentase >= 100) {
          percentColor = _successColor;
        } else if (persentase >= 70) {
          percentColor = _warningColor;
        } else {
          percentColor = _errorColor;
        }

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _showCabangDetailDialog(cabang);
              },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(Icons.business, size: 18, color: Colors.orange),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cabang.cabang,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: _textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: percentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${persentase.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: percentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _backgroundColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Target',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: _textSecondary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Rp${formatAmount((cabang.target ?? 0).toStringAsFixed(0))}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            margin: EdgeInsets.symmetric(horizontal: 8),
                            color: Colors.grey.shade300,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Realisasi',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: _textSecondary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Rp${formatAmount((cabang.realisasi ?? 0).toStringAsFixed(0))}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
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
          ),
        );
      },
    );
  }

  void _showCabangDetailDialog(DataCapaianCabang cabang) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.business, size: 24, color: Colors.orange),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cabang.cabang,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.people, size: 12, color: _textSecondary),
                            SizedBox(width: 4),
                            Text(
                              '${cabang.jumlahMarketing} Marketing',
                              style: TextStyle(
                                fontSize: 12,
                                color: _textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildDetailRow("Target", "Rp${formatSmartAmount(cabang.target ?? 0)}"),
                    SizedBox(height: 8),
                    _buildDetailRow("Realisasi", "Rp${formatSmartAmount(cabang.realisasi ?? 0)}"),
                    SizedBox(height: 8),
                    _buildDetailRow("Persentase", "${(cabang.persentase ?? 0).toStringAsFixed(1)}%"),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("TUTUP"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    double totalPersentase = _totalTarget > 0
        ? (_totalRealisasi / _totalTarget) * 100
        : 0;

    Color percentColor;
    if (totalPersentase >= 100) {
      percentColor = _successColor;
    } else if (totalPersentase >= 70) {
      percentColor = _warningColor;
    } else {
      percentColor = _errorColor;
    }

    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _cardColor,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _showDetailDialog("Target", _totalTarget),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.flag, size: 12, color: _primaryColor),
                      SizedBox(width: 4),
                      Text(
                        'TARGET',
                        style: TextStyle(
                          fontSize: 9,
                          color: _textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Rp${formatSmartAmount(_totalTarget)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 30,
            color: Colors.grey.shade300,
          ),
          GestureDetector(
            onTap: () => _showDetailDialog("Realisasi", _totalRealisasi),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, size: 12, color: _successColor),
                      SizedBox(width: 4),
                      Text(
                        'REALISASI',
                        style: TextStyle(
                          fontSize: 9,
                          color: _textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Rp${formatSmartAmount(_totalRealisasi)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _successColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 30,
            color: Colors.grey.shade300,
          ),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: percentColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.trending_up,
                            size: 24,
                            color: percentColor,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '${totalPersentase.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: percentColor,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          totalPersentase >= 100
                              ? 'TARGET TERCAPAI'
                              : totalPersentase >= 70
                              ? 'MENDEKATI TARGET'
                              : 'DI BAWAH TARGET',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: percentColor,
                          ),
                        ),
                        SizedBox(height: 12),
                        _buildDetailRow("Target", "Rp${formatSmartAmount(_totalTarget)}"),
                        _buildDetailRow("Realisasi", "Rp${formatSmartAmount(_totalRealisasi)}"),
                        SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("TUTUP"),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.percent, size: 12, color: percentColor),
                      SizedBox(width: 4),
                      Text(
                        'CAPAIAN',
                        style: TextStyle(
                          fontSize: 9,
                          color: _textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(
                    '${totalPersentase.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: percentColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: _primaryColor,
            strokeWidth: 2,
          ),
          SizedBox(height: 12),
          Text(
            'Memuat Data...',
            style: TextStyle(
              fontSize: 14,
              color: _textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: _backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isByMarketing ? Icons.person : Icons.business,
              size: 36,
              color: _textSecondary,
            ),
          ),
          SizedBox(height: 16),
          Text(
            _selectedPeriode == null || _selectedTahun == null
                ? 'Pilih periode dan tahun terlebih dahulu'
                : 'Belum ada data capaian',
            style: TextStyle(
              fontSize: 14,
              color: _textPrimary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            _selectedPeriode == null || _selectedTahun == null
                ? 'Gunakan filter di atas untuk mencari data'
                : 'Klik tombol "CARI DATA" untuk menampilkan data',
            style: TextStyle(
              fontSize: 12,
              color: _textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> get PeriodeItems {
    return [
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
  }

  List<DropdownMenuItem<String>> get ThnItems {
    int currentYear = DateTime.now().year;
    int startYear = currentYear - 10;

    return List.generate(
      11,
          (index) {
        String year = (startYear + index).toString();
        return DropdownMenuItem(
          value: year,
          child: Text(year),
        );
      },
    );
  }
}