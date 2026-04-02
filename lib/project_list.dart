import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'config/app_config.dart';
import 'models/project_models.dart';
import 'project_form.dart';

class ProjectList extends StatefulWidget {
  const ProjectList({super.key});

  @override
  State<ProjectList> createState() => _ProjectListState();
}

class _ProjectListState extends State<ProjectList> {
  // Design Colors
  final Color _primaryColor = Colors.blue[800]!;
  final Color _accentColor = Colors.blue[700]!;
  final Color _backgroundColor = Color(0xFFF8FAFD);
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF2D3748);
  final Color _textSecondary = Color(0xFF718096);
  final Color _successColor = Color(0xFF48BB78);
  final Color _warningColor = Color(0xFFED8936);
  final Color _errorColor = Color(0xFFF56565);
  final Color _openColor = Colors.blue[700]!;
  final Color _closedColor = Colors.green[700]!;
  final Color _editColor = Colors.amber[700]!;
  final Color _deleteColor = Colors.red;

  // Controllers & Variables
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  String? _dbase;
  String? _user;
  String _selectedStatus = 'ALL';
  bool _isLoading = false;
  bool _isLoadingFilter = false;

  List<DataProject> _projects = [];
  List<DataProject> _filteredProjects = [];

  @override
  void initState() {
    super.initState();
    _initializeDates();
    _loadUserData();
  }

  void _initializeDates() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);

    _startDateController.text = DateFormat('yyyy-MM-dd').format(firstDayOfMonth);
    _endDateController.text = DateFormat('yyyy-MM-dd').format(now);
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dbase = prefs.getString('dbase');
      _user = prefs.getString('nama');
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProjects();
    });
  }

  Future<void> _loadProjects() async {
    if (_dbase == null || _user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/list'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "dbase": _dbase!,
          "user": _user!,
          "startDate": _startDateController.text,
          "endDate": _endDateController.text,
          "status": _selectedStatus,
          "search": _searchController.text.trim()
        },
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          List<DataProject> projects = [];
          for (var item in result['data']) {
            projects.add(DataProject.fromJson(item));
          }

          setState(() {
            _projects = projects;
            _filteredProjects = projects;
          });
        } else {
          _showSnackBar('Gagal mengambil data project: ${result['message']}', _errorColor);
        }
      } else {
        _showSnackBar('Gagal terhubung ke server', _errorColor);
      }
    } catch (e) {
      _showSnackBar('Error: $e', _errorColor);
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingFilter = false;
      });
    }
  }

  void _filterProjects() {
    setState(() {
      _isLoadingFilter = true;
    });
    _loadProjects();
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _showDatePicker(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _updateProjectStatusToFailed(String pjNomor) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/update'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "pj_nomor": pjNomor,
          "pj_status": "CLOSED",
          "pj_hasil": "FAILED"
        },
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          _showSnackBar('Project berhasil ditutup (FAILED)', _successColor);
          await _loadProjects();
        } else {
          _showSnackBar('Gagal update: ${result['message']}', _errorColor);
        }
      }
    } catch (e) {
      _showSnackBar('Error: $e', _errorColor);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showCloseFailedConfirmation(String pjNomor, String customerName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.warning, color: _errorColor, size: 24),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Close Project sebagai FAILED?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: _textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin menutup project ini sebagai FAILED?',
              style: TextStyle(color: _textSecondary),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nomor Project:',
                    style: TextStyle(
                      fontSize: 11,
                      color: _textSecondary,
                    ),
                  ),
                  Text(
                    pjNomor,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Customer:',
                    style: TextStyle(
                      fontSize: 11,
                      color: _textSecondary,
                    ),
                  ),
                  Text(
                    customerName,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _errorColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _errorColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: _errorColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Setelah ditutup, project tidak dapat diedit kembali',
                      style: TextStyle(
                        fontSize: 11,
                        color: _errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateProjectStatusToFailed(pjNomor);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _errorColor,
              foregroundColor: Colors.white,
            ),
            child: Text('Ya, Close sebagai FAILED'),
          ),
        ],
      ),
    );
  }

  void _deleteProject(String pjNomor, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _deleteColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.delete_outline, color: _deleteColor, size: 24),
            ),
            SizedBox(width: 12),
            Text('Hapus Project?', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Apakah Anda yakin ingin menghapus:'),
            SizedBox(height: 8),
            Text(pjNomor, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Data yang sudah dihapus tidak dapat dikembalikan',
                style: TextStyle(fontSize: 12, color: _textSecondary)),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDelete(pjNomor, index);
            },
            style: ElevatedButton.styleFrom(backgroundColor: _deleteColor),
            child: Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _performDelete(String pjNomor, int index) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/delete'),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"pj_nomor": pjNomor},
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success']) {
          _showSnackBar(result['message'], _successColor);
          setState(() {
            _projects.removeAt(index);
            _filteredProjects.removeAt(index);
          });
        } else {
          _showSnackBar(result['message'], _errorColor);
        }
      }
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', _errorColor);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateFormat('yyyy-MM-dd').parse(dateString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          // Fixed Header - DIKECILKAN
          _buildFixedHeader(),

          // Search & Filter Section - DIKECILKAN
          _buildSearchFilterSection(),

          // Project List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredProjects.isEmpty
                ? _buildEmptyState()
                : _buildProjectList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10), // DIKECILKAN DARI 12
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
              padding: EdgeInsets.all(5), // DIKECILKAN DARI 6
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8), // DIKECILKAN DARI 10
              ),
              child: Icon(Icons.assignment, color: Colors.white, size: 18), // DIKECILKAN DARI 20
            ),
            SizedBox(width: 10), // DIKECILKAN DARI 12
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Project",
                    style: TextStyle(
                      fontSize: 16, // DIKECILKAN DARI 18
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

  Widget _buildSearchFilterSection() {
    return Padding(
      padding: EdgeInsets.all(10), // DIKECILKAN DARI 12
      child: Column(
        children: [
          // Period Selection Card
          Container(
            padding: EdgeInsets.all(10), // DIKECILKAN DARI 12
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(10), // DIKECILKAN DARI 12
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4, // DIKECILKAN DARI 6
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                // Date Range Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dari Tanggal',
                              style: TextStyle(fontSize: 10, color: _textSecondary)), // DIKECILKAN DARI 11
                          SizedBox(height: 3), // DIKECILKAN DARI 4
                          GestureDetector(
                            onTap: () => _showDatePicker(_startDateController),
                            child: Container(
                              height: 34, // DIKECILKAN DARI 36
                              padding: EdgeInsets.symmetric(horizontal: 8), // DIKECILKAN DARI 10
                              decoration: BoxDecoration(
                                color: _backgroundColor,
                                borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, size: 13, color: _primaryColor), // DIKECILKAN DARI 14
                                  SizedBox(width: 5), // DIKECILKAN DARI 6
                                  Text(_startDateController.text,
                                      style: TextStyle(fontSize: 11, color: _textPrimary)), // DIKECILKAN DARI 12
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 6), // DIKECILKAN DARI 8
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sampai Tanggal',
                              style: TextStyle(fontSize: 10, color: _textSecondary)), // DIKECILKAN DARI 11
                          SizedBox(height: 3), // DIKECILKAN DARI 4
                          GestureDetector(
                            onTap: () => _showDatePicker(_endDateController),
                            child: Container(
                              height: 34, // DIKECILKAN DARI 36
                              padding: EdgeInsets.symmetric(horizontal: 8), // DIKECILKAN DARI 10
                              decoration: BoxDecoration(
                                color: _backgroundColor,
                                borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, size: 13, color: _primaryColor), // DIKECILKAN DARI 14
                                  SizedBox(width: 5), // DIKECILKAN DARI 6
                                  Text(_endDateController.text,
                                      style: TextStyle(fontSize: 11, color: _textPrimary)), // DIKECILKAN DARI 12
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10), // DIKECILKAN DARI 12

                // Status Filter & Search Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Status',
                              style: TextStyle(fontSize: 10, color: _textSecondary)), // DIKECILKAN DARI 11
                          SizedBox(height: 3), // DIKECILKAN DARI 4
                          Container(
                            height: 34, // DIKECILKAN DARI 36
                            padding: EdgeInsets.symmetric(horizontal: 8), // DIKECILKAN DARI 10
                            decoration: BoxDecoration(
                              color: _backgroundColor,
                              borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedStatus,
                                items: [
                                  DropdownMenuItem(value: 'ALL', child: Text('Semua', style: TextStyle(fontSize: 11))), // DIKECILKAN & DISINGKAT
                                  DropdownMenuItem(value: 'OPEN', child: Text('OPEN', style: TextStyle(fontSize: 11))), // DIKECILKAN
                                  DropdownMenuItem(value: 'CLOSED', child: Text('CLOSED', style: TextStyle(fontSize: 11))), // DIKECILKAN
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedStatus = value!;
                                  });
                                },
                                isExpanded: true,
                                icon: Icon(Icons.arrow_drop_down, size: 16, color: _primaryColor), // DIKECILKAN DARI 18
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 6), // DIKECILKAN DARI 8
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pencarian',
                              style: TextStyle(fontSize: 10, color: _textSecondary)), // DIKECILKAN DARI 11
                          SizedBox(height: 3), // DIKECILKAN DARI 4
                          Container(
                            height: 34, // DIKECILKAN DARI 36
                            decoration: BoxDecoration(
                              color: _backgroundColor,
                              borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            alignment: Alignment.center,
                            child: TextField(
                              controller: _searchController,
                              textAlign: TextAlign.left,
                              textAlignVertical: TextAlignVertical.center,
                              decoration: InputDecoration(
                                hintText: 'Cari project...',
                                hintStyle: TextStyle(fontSize: 11, color: _textSecondary), // DIKECILKAN DARI 12
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6), // DIKECILKAN
                                isDense: true,
                              ),
                              style: TextStyle(fontSize: 11, color: _textPrimary), // DIKECILKAN DARI 12
                              onChanged: (value) => _filterProjects(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10), // DIKECILKAN DARI 12

                // Add Project & Filter Button Row
                Row(
                  children: [
                    // Add Project Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProjectForm(
                                dbase: _dbase,
                                user: _user,
                                onProjectSaved: _loadProjects,
                              ),
                            ),
                          );
                        },
                        icon: Icon(Icons.add, size: 14, color: Colors.white), // DIKECILKAN DARI 16
                        label: Text('TAMBAH',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)), // DIKECILKAN & DISINGKAT
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 8), // DIKECILKAN DARI 10
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                          ),
                          elevation: 1, // DIKECILKAN DARI 2
                        ),
                      ),
                    ),
                    SizedBox(width: 6), // DIKECILKAN DARI 8
                    // Filter Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _filterProjects,
                        icon: Icon(Icons.filter_alt, size: 14, color: _primaryColor), // DIKECILKAN DARI 16
                        label: Text('FILTER',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _primaryColor)), // DIKECILKAN
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _primaryColor,
                          padding: EdgeInsets.symmetric(vertical: 8), // DIKECILKAN DARI 10
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                            side: BorderSide(color: _primaryColor, width: 1),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 10), // DIKECILKAN DARI 12

          // Summary Card - DIKECILKAN
          Container(
            padding: EdgeInsets.all(10), // DIKECILKAN DARI 12
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, _accentColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8), // DIKECILKAN DARI 10
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32, // DIKECILKAN DARI 36
                      height: 32, // DIKECILKAN DARI 36
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                      ),
                      child: Icon(Icons.assignment, size: 16, color: Colors.white), // DIKECILKAN DARI 18
                    ),
                    SizedBox(width: 10), // DIKECILKAN DARI 12
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Project',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 11, // DIKECILKAN DARI 12
                          ),
                        ),
                        SizedBox(height: 1), // DIKECILKAN DARI 2
                        Text(
                          _filteredProjects.length.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16, // DIKECILKAN DARI 18
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3), // DIKECILKAN
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16), // DIKECILKAN DARI 20
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6, // DIKECILKAN DARI 8
                        height: 6, // DIKECILKAN DARI 8
                        decoration: BoxDecoration(
                          color: _openColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 3), // DIKECILKAN DARI 4
                      Text(
                        _filteredProjects.where((p) => p.pjStatus == 'OPEN').length.toString(),
                        style: TextStyle(color: Colors.white, fontSize: 11), // DIKECILKAN DARI 12
                      ),
                      SizedBox(width: 6), // DIKECILKAN DARI 8
                      Container(
                        width: 6, // DIKECILKAN DARI 8
                        height: 6, // DIKECILKAN DARI 8
                        decoration: BoxDecoration(
                          color: _closedColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 3), // DIKECILKAN DARI 4
                      Text(
                        _filteredProjects.where((p) => p.pjStatus == 'CLOSED').length.toString(),
                        style: TextStyle(color: Colors.white, fontSize: 11), // DIKECILKAN DARI 12
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2), // DIKECILKAN DARI 12,4
      itemCount: _filteredProjects.length,
      itemBuilder: (context, index) {
        final project = _filteredProjects[index];
        return _buildProjectCard(project, index);
      },
    );
  }

  Widget _buildProjectCard(DataProject project, int index) {
    final isOpen = project.pjStatus == 'OPEN';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 4), // DIKECILKAN DARI 12,6
      elevation: 1, // DIKECILKAN DARI 2
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), // DIKECILKAN DARI 12
      child: Padding(
        padding: EdgeInsets.all(10), // DIKECILKAN DARI 12
        child: Column(
          children: [
            // Header Row - DIKECILKAN
            Row(
              children: [
                Container(
                  width: 36, // DIKECILKAN DARI 40
                  height: 36, // DIKECILKAN DARI 40
                  decoration: BoxDecoration(
                    color: isOpen ? _openColor.withOpacity(0.1) : _closedColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                  ),
                  child: Icon(
                    isOpen ? Icons.assignment_outlined : Icons.assignment_turned_in,
                    size: 18, // DIKECILKAN DARI 20
                    color: isOpen ? _openColor : _closedColor,
                  ),
                ),
                SizedBox(width: 10), // DIKECILKAN DARI 12
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.pjNomor,
                                  style: TextStyle(
                                    fontSize: 13, // DIKECILKAN DARI 14
                                    fontWeight: FontWeight.bold,
                                    color: _textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 1), // DIKECILKAN DARI 2
                                Text(
                                  project.cusNama,
                                  style: TextStyle(
                                    fontSize: 11, // DIKECILKAN DARI 12
                                    color: _textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Status Badge - DIKECILKAN
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3), // DIKECILKAN
                            decoration: BoxDecoration(
                              color: isOpen ? _openColor.withOpacity(0.1) : _closedColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4), // DIKECILKAN DARI 6
                              border: Border.all(
                                color: isOpen ? _openColor : _closedColor,
                                width: 0.8, // DIKECILKAN DARI 1
                              ),
                            ),
                            child: Text(
                              project.pjStatus,
                              style: TextStyle(
                                fontSize: 9, // DIKECILKAN DARI 10
                                fontWeight: FontWeight.bold,
                                color: isOpen ? _openColor : _closedColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (project.namaGrouppf != null && project.namaGrouppf!.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 2), // DIKECILKAN
                          child: Text(
                            project.namaGrouppf!,
                            style: TextStyle(
                              fontSize: 10, // DIKECILKAN DARI 11
                              color: _textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 6), // DIKECILKAN DARI 8

            // Details Row - DIKECILKAN
            Container(
              padding: EdgeInsets.all(6), // DIKECILKAN DARI 8
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text('Tanggal',
                            style: TextStyle(fontSize: 9, color: _textSecondary)), // DIKECILKAN DARI 10
                        SizedBox(height: 1), // DIKECILKAN DARI 2
                        Text(_formatDate(project.pjTanggal),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)), // DIKECILKAN DARI 11
                      ],
                    ),
                  ),
                  Container(width: 0.8, height: 16, color: Colors.grey.shade300), // DIKECILKAN DARI 1,20
                  Expanded(
                    child: Column(
                      children: [
                        Text('Hasil',
                            style: TextStyle(fontSize: 9, color: _textSecondary)), // DIKECILKAN DARI 10
                        SizedBox(height: 1), // DIKECILKAN DARI 2
                        Text(
                          project.pjHasil?.isNotEmpty == true ? project.pjHasil! : '-',
                          style: TextStyle(
                            fontSize: 10, // DIKECILKAN DARI 11
                            fontWeight: FontWeight.w600,
                            color: project.pjHasil == 'SUCCESS'
                                ? _successColor
                                : project.pjHasil == 'FAILED'
                                ? _errorColor
                                : _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 0.8, height: 16, color: Colors.grey.shade300), // DIKECILKAN DARI 1,20
                  Expanded(
                    child: Column(
                      children: [
                        Text('Group Produk',
                            style: TextStyle(fontSize: 9, color: _textSecondary)), // DIKECILKAN DARI 10
                        SizedBox(height: 1), // DIKECILKAN DARI 2
                        Text(
                          project.pjKdGrouppf?.toString() ?? '-',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600), // DIKECILKAN DARI 11
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 6), // DIKECILKAN DARI 8

            // Action Buttons - DIKECILKAN
            if (isOpen)
              Row(
                children: [
                  // CLOSE FAILED Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showCloseFailedConfirmation(project.pjNomor, project.cusNama),
                      icon: Icon(Icons.close, size: 12, color: Colors.white), // DIKECILKAN DARI 14
                      label: Text('CLOSE FAILED',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)), // DIKECILKAN DARI 11
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _errorColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 8), // DIKECILKAN DARI 10
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 6), // DIKECILKAN DARI 8
                  // Delete Button
                  Container(
                    width: 42, // DIKECILKAN DARI 48
                    height: 36, // DIKECILKAN DARI 40
                    decoration: BoxDecoration(
                      color: _deleteColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6), // DIKECILKAN DARI 8
                      border: Border.all(color: _deleteColor.withOpacity(0.3)),
                    ),
                    child: IconButton(
                      onPressed: () => _deleteProject(project.pjNomor, index),
                      icon: Icon(Icons.delete_outline, size: 16, color: _deleteColor), // DIKECILKAN DARI 18
                      padding: EdgeInsets.zero,
                      tooltip: 'Hapus Project',
                    ),
                  ),
                ],
              )
            // else
            //   Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       Text(
            //         'Project sudah ditutup',
            //         style: TextStyle(
            //           fontSize: 10,
            //           color: _textSecondary,
            //           fontStyle: FontStyle.italic,
            //         ),
            //       ),
            //       Container(
            //         padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            //         decoration: BoxDecoration(
            //           color: Colors.grey.shade100,
            //           borderRadius: BorderRadius.circular(6),
            //         ),
            //         child: Row(
            //           children: [
            //             Icon(Icons.info_outline, size: 10, color: _textSecondary),
            //             SizedBox(width: 3),
            //             Text(
            //               'Tidak bisa dihapus',
            //               style: TextStyle(
            //                 fontSize: 9,
            //                 color: _textSecondary,
            //               ),
            //             ),
            //           ],
            //         ),
            //       ),
            //     ],
            //   ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: _primaryColor, strokeWidth: 2), // DIKECILKAN
          SizedBox(height: 12), // DIKECILKAN DARI 16
          Text('Memuat Data Project...', style: TextStyle(fontSize: 14, color: _textPrimary)), // DIKECILKAN
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 50, color: _textSecondary), // DIKECILKAN DARI 60
          SizedBox(height: 12), // DIKECILKAN DARI 16
          Text(
            _searchController.text.isEmpty
                ? 'Belum ada project'
                : 'Project tidak ditemukan',
            style: TextStyle(fontSize: 14, color: _textPrimary), // DIKECILKAN DARI 16
          ),
          SizedBox(height: 6), // DIKECILKAN DARI 8
          Text(
            'Klik tombol "TAMBAH" untuk membuat project',
            style: TextStyle(fontSize: 11, color: _textSecondary), // DIKECILKAN DARI 12
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}