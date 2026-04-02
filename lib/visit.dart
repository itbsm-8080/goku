import 'package:flutter/material.dart';
import 'package:goku/models/customer_model.dart';
import 'dart:io';
import 'package:location/location.dart' as locationv2;
import 'package:trust_location/trust_location.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'config/app_config.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:async';
import 'package:deep_pick/deep_pick.dart';
import 'security_check.dart';

class Visit extends StatefulWidget {
  const Visit({super.key});

  @override
  State<Visit> createState() => _VisitState();
}

class _VisitState extends State<Visit> {
  locationv2.Location lokasi = locationv2.Location();
  final TextStyle whiteText = TextStyle(color: Colors.white);
  File? _imagepath;
  File? _img;

  TextEditingController _customer = TextEditingController();
  TextEditingController lat = TextEditingController();
  TextEditingController long = TextEditingController();
  TextEditingController keterangan = TextEditingController();
  TextEditingController editingController = TextEditingController();

  String? _selectedKeperluan;
  String? _selectedCustomer;
  List _listCustomer = [];

  bool _isLoading = false;
  bool _isGettingLocation = false;

  bool _securityChecked = false;


  final List<String> keperluan = ['BMHP', 'ALAT'];

  String? _selectedProject;
  String? _projectNomor;
  List<Map<String, dynamic>> _projectList = [];
  bool _isLoadingProjects = false;
  TextEditingController _projectController = TextEditingController();

  TextEditingController _projectSearchController = TextEditingController();
  List<Map<String, dynamic>> _filteredProjectList = [];

  @override
  void dispose() {
    _customer.dispose();
    lat.dispose();
    long.dispose();
    keterangan.dispose();
    editingController.dispose();
    _projectController.dispose();
    _projectSearchController.dispose();
    TrustLocation.stop();

    _imagepath = null;
    _img = null;
    super.dispose();
  }

  @override
  void initState() {
    _loadEssentialData();
    super.initState();
  }

  void _loadEssentialData() async {
    try {
      await _ambilCustomer().timeout(Duration(seconds: 10));
    } catch (e) {
    }
  }

  _validasiInput() async {
    if (_isLoading) return;

    if (_selectedCustomer == null || _selectedCustomer!.isEmpty) {
      _showSnackBar('Silahkan pilih customer!', Colors.orange);
      return;
    }

    if (lat.text.isEmpty || long.text.isEmpty) {
      _showSnackBar('Silahkan ambil lokasi!', Colors.orange);
      return;
    }

    if (_selectedKeperluan == null || _selectedKeperluan!.isEmpty) {
      _showSnackBar('Silahkan pilih keperluan!', Colors.orange);
      return;
    }

    if (keterangan.text.isEmpty) {
      _showSnackBar('Silahkan isi keterangan!', Colors.orange);
      return;
    }

    if (_img == null) {
      _showSnackBar('Mohon ambil foto terlebih dahulu!', Colors.orange);
      return;
    }

    _kirimData();
  }

  _kirimData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? nama = prefs.getString("nama");

      if (nama == null) {
        throw Exception('Data user tidak ditemukan');
      }

      DateTime tgl = DateTime.now();
      String tanggal_saat_ini = DateFormat('yyyy-MM-dd').format(tgl);

      final visitResponse = await http.post(
        Uri.parse("${AppConfig.baseUrl}/visit-sebelum"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"user": nama, "tanggal": tanggal_saat_ini},
      ).timeout(Duration(seconds: 15));

      if (visitResponse.statusCode != 200) {
        throw Exception('Gagal mengambil data visit sebelumnya');
      }

      final datavisit = jsonDecode(visitResponse.body);
      final latitude_sebelum = pick(datavisit, 'data', 0, 'latitude').asStringOrNull();
      final longitude_sebelum = pick(datavisit, 'data', 0, 'longitude').asStringOrNull();
      final lat1 = latitude_sebelum ?? lat.text;
      final long1 = longitude_sebelum ?? long.text;

      final jarakResponse = await http.get(
        Uri.parse("https://maps.googleapis.com/maps/api/distancematrix/json?origins=$lat1,$long1&destinations=${lat.text},${long.text}&mode=motorcycle&language=en-EN&sensor=false&key=AIzaSyD809EA63Ns4vQCJnzE0woZx7PCDYoIoSQ"),
      ).timeout(Duration(seconds: 15));

      if (jarakResponse.statusCode != 200) {
        throw Exception('Gagal menghitung jarak');
      }

      final datajarak = jsonDecode(jarakResponse.body);
      final jarak = pick(datajarak, 'rows', 0, 'elements', 0, 'distance', 'value').asStringOrNull() ?? '0';

      final uri = Uri.parse('${AppConfig.baseUrl}/upload');
      var request = http.MultipartRequest('POST', uri);

      var httpImage = await http.MultipartFile.fromPath(
        'foto',
        _img!.path,
        filename: 'visit_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      request.files.add(httpImage);

      request.fields['cus_kode'] = _selectedCustomer!;
      request.fields['user'] = nama;
      request.fields['latitude'] = lat.text;
      request.fields['longitude'] = long.text;
      request.fields['keperluan'] = _selectedKeperluan!;
      request.fields['note'] = keterangan.text;
      request.fields['jarak'] = jarak;

      if (_projectNomor != null && _projectNomor!.isNotEmpty) {
        request.fields['pj_nomor'] = _projectNomor!;
      }

      final response = await request.send().timeout(Duration(seconds: 45));

      if (response.statusCode == 200) {
        _showSnackBar('Data kunjungan berhasil dikirim!', Colors.green);
        Future.delayed(Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context);
        });
      } else {
        throw Exception('Gagal mengupload data');
      }

    } on TimeoutException catch (_) {
      _showSnackBar('Koneksi timeout. Coba lagi.', Colors.red);
    } on SocketException catch (_) {
      _showSnackBar('Tidak terhubung ke internet.', Colors.red);
    } catch (e) {
      _showSnackBar('Error: $e', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchProjects(String cusKode) async {
    if (cusKode.isEmpty) {
      setState(() {
        _projectList = [];
        _filteredProjectList = [];
        _selectedProject = null;
        _projectNomor = null;
        _projectController.clear();
        _projectSearchController.clear();
      });
      return;
    }

    setState(() {
      _isLoadingProjects = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? nama = prefs.getString("nama");
      final String? dbase = prefs.getString("dbase");

      if (nama == null || dbase == null) {
        throw Exception('Data user tidak ditemukan');
      }

      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/project/by-customer"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "user": nama,
          "cus_kode": cusKode,
          "dbase": dbase,
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _projectList = List<Map<String, dynamic>>.from(result['data']);
            _filteredProjectList = List.from(_projectList);

            if (_projectList.isEmpty) {
              _selectedProject = null;
              _projectNomor = null;
              _projectController.text = "Tidak ada project OPEN";
            } else {
              _projectSearchController.clear();
            }
          });
        } else {
          setState(() {
            _projectList = [];
            _filteredProjectList = [];
            _projectController.text = "Gagal load project";
          });
        }
      } else {
        throw Exception('Gagal mengambil data project');
      }
    } catch (e) {
      print('Error fetching projects: $e');
      setState(() {
        _projectList = [];
        _filteredProjectList = [];
        _projectController.text = "Error loading project";
      });
    } finally {
      setState(() {
        _isLoadingProjects = false;
      });
    }
  }

  void _filterProjects(String searchText) {
    setState(() {
      if (searchText.isEmpty) {
        _filteredProjectList = List.from(_projectList);
      } else {
        _filteredProjectList = _projectList.where((project) {
          final noProject = project['pj_nomor']?.toString().toLowerCase() ?? '';
          final groupPF = project['nama_grouppf']?.toString().toLowerCase() ?? '';
          final customer = project['customer_nama']?.toString().toLowerCase() ?? '';
          final searchLower = searchText.toLowerCase();

          return noProject.contains(searchLower) ||
              groupPF.contains(searchLower) ||
              customer.contains(searchLower);
        }).toList();
      }
    });
  }

  Future<File> _compressImageForLowEnd(File originalImage) async {
    try {
      // Cek size file tanpa baca seluruh bytes ke memory
      final fileStat = await originalImage.stat();
      final int fileSizeInBytes = fileStat.size;
      final int fileSizeInKB = fileSizeInBytes ~/ 1024;

      print('📸 Original size: $fileSizeInKB KB');

      // Jika file sudah kecil, langsung return (paling cepat)
      if (fileSizeInKB < 400) {
        return originalImage;
      }

      final Directory dir = await getTemporaryDirectory();
      final String targetPath = p.join(dir.path, 'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg');

      // Gunakan setting FIXED (lebih cepat daripada adaptive)
      int quality;
      int maxDimension;

      // Setting sederhana berdasarkan size saja
      if (fileSizeInKB > 2000) {
        quality = 70;
        maxDimension = 1024;
      } else if (fileSizeInKB > 1000) {
        quality = 75;
        maxDimension = 1200;
      } else {
        quality = 80; // Default quality bagus
        maxDimension = 1440;
      }

      //print('⚡ Compression: $quality% quality, max $maxDimensionpx');

      // Single compression pass (lebih cepat)
      final XFile? compressedFile = await FlutterImageCompress.compressAndGetFile(
        originalImage.path,
        targetPath,
        quality: quality,
        minWidth: maxDimension,
        minHeight: maxDimension,
        autoCorrectionAngle: false, // Nonaktifkan, berat untuk CPU
        keepExif: false, // Nonaktifkan, hemat memory
      );

      if (compressedFile == null) {
        return originalImage; // Fallback cepat
      }

      final File resultFile = File(compressedFile.path);

      // Cek size hasil tanpa baca seluruh file
      final compressedStat = await resultFile.stat();
      final int compressedSizeKB = compressedStat.size ~/ 1024;

      print('✅ Compressed: $compressedSizeKB KB');

      // Jika masih terlalu besar, gunakan fallback
      if (compressedSizeKB > 700) {
        print('⚠️ Still large, using fallback compression');
        return await _fallbackCompression(originalImage);
      }

      return resultFile;

    } catch (e) {
      print('❌ Compression error, using original');
      return originalImage; // Fail-safe: return original
    }
  }

  // Fallback compression yang SUPER ringan
  Future<File> _fallbackCompression(File originalImage) async {
    try {
      final Directory dir = await getTemporaryDirectory();
      final String targetPath = p.join(dir.path, 'fallback_${DateTime.now().millisecondsSinceEpoch}.jpg');

      // Setting paling ringan
      final XFile? compressedFile = await FlutterImageCompress.compressAndGetFile(
        originalImage.path,
        targetPath,
        quality: 65, // Quality cukup
        minWidth: 800,  // Resolution rendah
        minHeight: 800,
        autoCorrectionAngle: false,
        keepExif: false,
      );

      return compressedFile != null ? File(compressedFile.path) : originalImage;
    } catch (e) {
      return originalImage;
    }
  }

  // ========== AMBIL FOTO - OPTIMIZED UNTUK HP RENDAH ==========
  Future<void> getImage() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Ambil foto dengan setting ringan
      final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 85, // Tidak perlu 100%
        maxWidth: 1600,   // Batasi dari awal
        maxHeight: 1600,
      ).timeout(Duration(seconds: 15)); // Timeout cepat

      if (picked == null) {
        setState(() { _isLoading = false; });
        return;
      }

      final File originalImage = File(picked.path);

      // Kompresi di background tanpa blocking UI
      _processImageInBackground(originalImage);

    } on TimeoutException catch (_) {
      setState(() { _isLoading = false; });
      _showSnackBar('Timeout mengambil foto', Colors.red);
    } catch (e) {
      setState(() { _isLoading = false; });
      _showSnackBar('Error: $e', Colors.red);
    }
  }

  void _processImageInBackground(File originalImage) async {
    try {
      final File compressedImage = await _compressImageForLowEnd(originalImage);

      final fileStat = await compressedImage.stat();
      final int finalSizeKB = fileStat.size ~/ 1024;

      if (mounted) {
        setState(() {
          _imagepath = compressedImage;
          _img = compressedImage;
          _isLoading = false;
        });

        final message = finalSizeKB > 500
            ? 'Foto siap (${finalSizeKB}KB)'
            : 'Foto siap (${finalSizeKB}KB) ✅';

      }

    } catch (e) {
      if (mounted) {
        setState(() {
          _imagepath = originalImage;
          _img = originalImage;
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> requestPermission() async {
    try {
      bool serviceEnabled = await lokasi.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await lokasi.requestService();
        if (!serviceEnabled) return false;
      }

      locationv2.PermissionStatus permissionGranted = await lokasi.hasPermission();
      if (permissionGranted == locationv2.PermissionStatus.denied) {
        permissionGranted = await lokasi.requestPermission();
        if (permissionGranted != locationv2.PermissionStatus.granted) {
          return false;
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> getLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
    });

    StreamSubscription? subscription;

    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) {
        throw Exception('Izin lokasi tidak diberikan. Pastikan GPS aktif dan izin diberikan.');
      }

      bool serviceEnabled = await lokasi.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await lokasi.requestService();
        if (!serviceEnabled) {
          throw Exception('GPS tidak aktif. Silakan aktifkan GPS di settings.');
        }
      }

      bool securityPassed = await SecurityCheck.performSecurityCheck(context);

      if (!securityPassed) {
        return;
      }

      if (mounted) {
        setState(() {
          _securityChecked = true;
        });
      }

      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        _showSnackBar('Mencari sinyal GPS...', Colors.blue);

        TrustLocation.start(3);

        int attemptCount = 0;
        const int maxAttempts = 5;

        subscription = TrustLocation.onChange.listen((values) {
          try {
            attemptCount++;
            final double? latValue = double.tryParse(values.latitude.toString());
            final double? longValue = double.tryParse(values.longitude.toString());

            print('📍 GPS Attempt $attemptCount: $latValue, $longValue');

            if (latValue != null &&
                longValue != null &&
                latValue != 0.0 &&
                longValue != 0.0 &&
                latValue >= -90 && latValue <= 90 &&
                longValue >= -180 && longValue <= 180) {

              if (mounted) {
                setState(() {
                  lat.text = latValue.toStringAsFixed(6);
                  long.text = longValue.toStringAsFixed(6);
                  _isGettingLocation = false;
                });
              }

              TrustLocation.stop();
              subscription?.cancel();
              _showSnackBar('Lokasi berhasil: ${latValue.toStringAsFixed(4)}, ${longValue.toStringAsFixed(4)}', Colors.green);
              return;
            }

            if (attemptCount >= maxAttempts) {
              _showSnackBar('Sinyal GPS lemah. Cari tempat terbuka.', Colors.orange);
            }

          } catch (e) {
            print('❌ GPS parsing error: $e');
          }
        });

        Future.delayed(Duration(seconds: 5), () {
          if (_isGettingLocation) {
            _showSnackBar('Still searching GPS...', Colors.blue);
          }
        });

        Future.delayed(Duration(seconds: 15), () {
          if (_isGettingLocation && mounted) {
            subscription?.cancel();
            TrustLocation.stop();
            setState(() {
              _isGettingLocation = false;
            });
            _showSnackBar('Timeout: Sinyal GPS tidak ditemukan. Pastikan:\n• GPS aktif\n• Lokasi terbuka\n• Tidak dalam gedung', Colors.red);
          }
        });
      }

    } catch (e) {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }

      String errorMessage = 'Gagal mengambil lokasi: ';
      if (e.toString().contains('permission')) {
        errorMessage += 'Izin lokasi ditolak. Berikan izin di Settings.';
      } else if (e.toString().contains('GPS') || e.toString().contains('service')) {
        errorMessage += 'GPS tidak aktif. Aktifkan di Settings.';
      } else {
        errorMessage += e.toString();
      }

      _showSnackBar(errorMessage, Colors.red);
    }
  }

  _cariCustomer(cus_nama) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? dbase = prefs.getString("dbase");

      final response = await http.post(
          Uri.parse("${AppConfig.baseUrl}/customer/cari"),
          headers: {"Content-Type": "application/x-www-form-urlencoded"},
          body: {"dbase": dbase, "cus_nama": cus_nama}
      ).timeout(Duration(seconds: 10));

      print("dsini customer");
      print(response);

      if (response.statusCode == 200) {
        List allCustomer = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
        List<DataCustomer> customerModels = [];

        allCustomer.forEach((element) {
          customerModels.add(DataCustomer(
            cusKode: element['Cus_kode']?.toString() ?? '',
            cusNama: element['Cus_nama']?.toString() ?? '',
            cusAlamat: element['Cus_alamat']?.toString() ?? '',
            cusKota: element['Cus_kota']?.toString() ?? '',
            cusFax: element['Cus_fax']?.toString() ?? '',
            cusTelp: element['Cus_telp']?.toString() ?? '',
            cusCp: element['Cus_CP']?.toString() ?? '',
            cusEmail: element['cus_email']?.toString() ?? '',
            cusPiutang: element['Cus_piutang']?.toString() ?? '',
            cusJcKode: element['cus_jc_kode']?.toString() ?? '',
            cusTop: element['cus_top']?.toString() ?? '',
            cusShipaddress: element['cus_shipaddress']?.toString() ?? '',
            cusNpwp: element['cus_npwp']?.toString() ?? '',
            cusNamanpwp: element['cus_namanpwp']?.toString() ?? '',
            cusAlamatnpwp: element['cus_alamatnpwp']?.toString() ?? '',
            cusKotanpwp: element['cus_kotanpwp']?.toString() ?? '',
            dateCreate: element['date_create']?.toString() ?? '',
            dateModified: element['date_modified']?.toString() ?? '',
            userCreate: element['user_create']?.toString() ?? '',
            userModified: element['user_modified']?.toString() ?? '',
            cusCabang: element['cus_cabang']?.toString() ?? '',
            cusGcKode: element['cus_gc_kode']?.toString() ?? '',
            cusLocked: element['cus_locked'],
          ));
        });

        if (mounted) {
          setState(() {
            _listCustomer = customerModels;
          });
        }
      }
    } catch (e) {
    }
  }

  _ambilCustomer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? dbase = prefs.getString("dbase");

      var response = await http.post(
          Uri.parse('${AppConfig.baseUrl}/customer'),
          headers: {"Content-Type": "application/x-www-form-urlencoded"},
          body: {"dbase": dbase}
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        List allCustomer = (jsonDecode(response.body) as Map<String, dynamic>)['data'];
        List<DataCustomer> customerModels = [];

        allCustomer.forEach((element) {
          customerModels.add(DataCustomer(
            cusKode: element['Cus_kode']?.toString() ?? '',
            cusNama: element['Cus_nama']?.toString() ?? '',
            cusAlamat: element['Cus_alamat']?.toString() ?? '',
            cusKota: element['Cus_kota']?.toString() ?? '',
            cusFax: element['Cus_fax']?.toString() ?? '',
            cusTelp: element['Cus_telp']?.toString() ?? '',
            cusCp: element['Cus_CP']?.toString() ?? '',
            cusEmail: element['cus_email']?.toString() ?? '',
            cusPiutang: element['Cus_piutang']?.toString() ?? '',
            cusJcKode: element['cus_jc_kode']?.toString() ?? '',
            cusTop: element['cus_top']?.toString() ?? '',
            cusShipaddress: element['cus_shipaddress']?.toString() ?? '',
            cusNpwp: element['cus_npwp']?.toString() ?? '',
            cusNamanpwp: element['cus_namanpwp']?.toString() ?? '',
            cusAlamatnpwp: element['cus_alamatnpwp']?.toString() ?? '',
            cusKotanpwp: element['cus_kotanpwp']?.toString() ?? '',
            dateCreate: element['date_create']?.toString() ?? '',
            dateModified: element['date_modified']?.toString() ?? '',
            userCreate: element['user_create']?.toString() ?? '',
            userModified: element['user_modified']?.toString() ?? '',
            cusCabang: element['cus_cabang']?.toString() ?? '',
            cusGcKode: element['cus_gc_kode']?.toString() ?? '',
            cusLocked: element['cus_locked'],
          ));
        });

        if (mounted) {
          setState(() {
            _listCustomer = customerModels;
          });
        }
      }
    } catch (e) {
      // Silent fail
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _showDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(10),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 400.0,
                    width: 300.0,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: TextField(
                            controller: editingController,
                            onChanged: (value) {
                              setState(() {
                                _cariCustomer(value);
                              });
                            },
                            decoration: InputDecoration(
                              labelText: 'Cari',
                              suffixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _listCustomer.isEmpty
                              ? Center(
                            child: Text(
                              editingController.text.isEmpty
                                  ? 'Ketik untuk mencari customer...'
                                  : 'Tidak ada customer ditemukan',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                              : ListView.builder(
                            itemCount: _listCustomer.length,
                            itemBuilder: (BuildContext context, int index) {
                              DataCustomer customer = _listCustomer[index];
                              return ListTile(
                                onTap: () {
                                  Navigator.pop(context);
                                  setState(() {
                                    _selectedProject = null;
                                    _projectNomor = null;
                                    _projectController.clear();
                                    _projectList = [];

                                    _customer.text = customer.cusNama;
                                    _selectedCustomer = customer.cusKode;
                                  });

                                  _fetchProjects(customer.cusKode!);
                                },
                                title: Text('${customer.cusNama}'),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Kode: ${customer.cusKode}"),
                                    // if (customer.cusAlamat != null && customer.cusAlamat!.isNotEmpty)
                                    //   Text(
                                    //     "Alamat: ${customer.cusAlamat}",
                                    //     style: TextStyle(fontSize: 12, color: Colors.grey),
                                    //     overflow: TextOverflow.ellipsis,
                                    //   ),
                                  ],
                                ),
                              );
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBody(context),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Mengirim data...',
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

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildHeader(),
            SizedBox(height: 10),
            Center(
              child: Column(
                children: [
                  _imagepath != null
                      ? Image.file(
                    _imagepath!,
                    width: 250,
                    height: 250,
                    fit: BoxFit.cover,
                  )
                      : Image.asset('assets/thumb.jpg',
                      width: 250, height: 250, fit: BoxFit.cover),
                  SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: Icon(Icons.camera_front),
                    onPressed: getImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      foregroundColor: Colors.white,
                    ),
                    label: Text("Ambil Foto"),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(15, 20, 15, 0),
              child: Column(children: [
                Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: GestureDetector(
                    child: TextFormField(
                      controller: _customer,
                      readOnly: true,
                      onTap: _showDialog,
                      decoration: InputDecoration(
                        labelText: 'Pilih Customer',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: GestureDetector(
                    onTap: () {
                      if (!_isLoadingProjects && _selectedCustomer != null) {
                        _showProjectDialog();
                      }
                    },
                    child: Container(
                      height: 60, // SAMA DENGAN TEXTFORMFIELD LAIN
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_projectNomor != null && _projectNomor!.isNotEmpty)
                                  Text(
                                    'Project:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                _isLoadingProjects
                                    ? Text(
                                  'Loading project...',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                  ),
                                )
                                    : Text(
                                  _projectNomor ?? 'Pilih project',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _projectNomor != null
                                        ? Colors.black
                                        : Colors.grey,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (_isLoadingProjects)
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(padding: EdgeInsets.only(top: 20)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextFormField(
                        readOnly: true,
                        controller: lat,
                        decoration: InputDecoration(
                          labelText: 'Latitude',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: TextFormField(
                        readOnly: true,
                        controller: long,
                        decoration: InputDecoration(
                          labelText: 'Longitude',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: ElevatedButton.icon(
                        onPressed: _isGettingLocation ? null : getLocation,
                        icon: _isGettingLocation
                            ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : Icon(Icons.location_on),
                        label: Text(_isGettingLocation ? "..." : "Ambil"),
                        style: ButtonStyle(
                          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                          ),
                          backgroundColor: MaterialStateProperty.all(Colors.blue[800]),
                          foregroundColor: MaterialStateProperty.all(Colors.white),
                        ),
                      ),
                    )
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: DropdownButtonFormField2(
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    isExpanded: true,
                    hint: Text('Pilih Keperluan', style: TextStyle(fontSize: 14)),
                    icon: Icon(Icons.arrow_drop_down, color: Colors.black45),
                    iconSize: 30,
                    buttonHeight: 60,
                    buttonPadding: EdgeInsets.only(left: 20, right: 10),
                    dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
                    items: keperluan.map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item, style: TextStyle(fontSize: 14)),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedKeperluan = value.toString();
                      });
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: TextFormField(
                    keyboardType: TextInputType.text,
                    controller: keterangan,
                    decoration: InputDecoration(
                      labelText: 'Keterangan',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: SizedBox(
                    width: 500,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _validasiInput,
                      child: _isLoading
                          ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text("Kirim", style: TextStyle(fontSize: 20)),
                      style: ButtonStyle(
                        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                        ),
                        backgroundColor: MaterialStateProperty.all(Colors.blue[800]),
                        foregroundColor: MaterialStateProperty.all(Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ]),
            )
          ],
        ),
      ),
    );
  }

  void _showProjectDialog() {
    if (_projectList.isEmpty || _isLoadingProjects) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        String searchText = '';
        List<Map<String, dynamic>> filteredList = List.from(_projectList);

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Pilih Project'),
              content: Container(
                width: double.maxFinite,
                height: 450, // Tambah tinggi untuk search bar
                child: Column(
                  children: [
                    // SEARCH BAR
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari project...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        ),
                        onChanged: (value) {
                          setState(() {
                            searchText = value;
                            if (value.isEmpty) {
                              filteredList = List.from(_projectList);
                            } else {
                              filteredList = _projectList.where((project) {
                                final noProject = project['pj_nomor']?.toString().toLowerCase() ?? '';
                                final groupPF = project['nama_grouppf']?.toString().toLowerCase() ?? '';
                                final customer = project['customer_nama']?.toString().toLowerCase() ?? '';
                                final searchLower = value.toLowerCase();

                                return noProject.contains(searchLower) ||
                                    groupPF.contains(searchLower) ||
                                    customer.contains(searchLower);
                              }).toList();
                            }
                          });
                        },
                      ),
                    ),
                    // LIST PROJECT
                    Expanded(
                      child: filteredList.isEmpty
                          ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 50, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              searchText.isEmpty
                                  ? 'Tidak ada project OPEN'
                                  : 'Tidak ditemukan: "$searchText"',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                            if (searchText.isNotEmpty)
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    searchText = '';
                                    filteredList = List.from(_projectList);
                                  });
                                },
                                child: Text('Reset Pencarian'),
                              ),
                          ],
                        ),
                      )
                          : ListView.builder(
                        itemCount: filteredList.length,
                        itemBuilder: (BuildContext context, int index) {
                          final project = filteredList[index];
                          return Container(
                            margin: EdgeInsets.only(bottom: 8.0),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _selectedProject == project['pj_nomor']
                                    ? Colors.blue
                                    : Colors.grey.shade300,
                                width: _selectedProject == project['pj_nomor'] ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              title: Text(
                                '${project['pj_nomor']}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[800],
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  if (project['nama_grouppf'] != null && project['nama_grouppf'].toString().isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 2),
                                      child: Text(
                                        '${project['nama_grouppf']}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                    ),
                                  if (project['customer_nama'] != null && project['customer_nama'].toString().isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 2),
                                      child: Text(
                                        '${project['customer_nama']}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[700],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  Text(
                                    '${project['pj_tanggal_format']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                setState(() {
                                  _selectedProject = project['pj_nomor'];
                                  _projectNomor = project['pj_nomor'];
                                  _projectController.text = project['pj_nomor'];
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (_projectNomor != null)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        _selectedProject = null;
                        _projectNomor = null;
                        _projectController.text = '';
                      });
                    },
                    child: Text(
                      'Hapus Pilihan',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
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
                "Visit",
                style: whiteText.copyWith(fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
            ]),
          )
        ],
      ),
    );
  }
}