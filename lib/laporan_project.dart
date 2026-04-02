import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'config/app_config.dart';
import 'project_detail_screen.dart';
import 'dart:math';
import 'dart:async';

class LaporanProject extends StatefulWidget {
  const LaporanProject({super.key});

  @override
  State<LaporanProject> createState() => _LaporanProjectState();
}

class _LaporanProjectState extends State<LaporanProject> {
  final Color _primaryColor = Colors.blue[800]!;
  final Color _primaryLight = Colors.blue[50]!;
  final Color _accentColor = Colors.blue[600]!;
  final Color _backgroundColor = Color(0xFFF8FAFD);
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF2D3748);
  final Color _textSecondary = Color(0xFF718096);
  final Color _successColor = Color(0xFF48BB78);
  final Color _errorColor = Color(0xFFF56565);
  final Color _openColor = Colors.blue[600]!;
  final Color _closedColor = Colors.green[600]!;
  final Color _borderColor = Color(0xFFE2E8F0);

  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  String _selectedStatus = 'ALL';
  String? _selectedUser;
  List<Map<String, dynamic>> _userList = [];

  String? _currentUser;
  int? _currentUserStatus;
  bool _isLoading = false;
  bool _isLoadingUsers = false;

  List<ProjectLaporan> _projectList = [];
  List<ProjectLaporan> _filteredList = [];
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  Map<int, bool> _expandedStates = {};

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
      _currentUser = prefs.getString('nama');
      _currentUserStatus = prefs.getInt('status');
    });

    if (_currentUserStatus == 99) {
      _loadUsersForFilter();
    }
  }

  Future<void> _loadUsersForFilter() async {
    setState(() => _isLoadingUsers = true);
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/project/users'),
        headers: {"Content-Type": "application/json"},
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          final users = List<Map<String, dynamic>>.from(result['data']);
          final filteredUsers = users.where((user) {
            final value = user['pj_user'];
            return value != 'ALL';
          }).toList();

          setState(() {
            _userList = filteredUsers;
            _selectedUser = 'ALL';
          });
        }
      }
    } catch (e) {
      print('Error loading users: $e');
    } finally {
      setState(() => _isLoadingUsers = false);
    }
  }

  Future<void> _loadLaporan() async {
    if (_startDateController.text.isEmpty || _endDateController.text.isEmpty) {
      _showSnackBar('Harap isi tanggal mulai dan akhir', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    _expandedStates.clear();

    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUserDbase = prefs.getString('dbase');

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/laporan'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "startDate": _startDateController.text,
          "endDate": _endDateController.text,
          "status": _selectedStatus,
          "user": _selectedUser,
          "currentUser": _currentUser,
          "currentUserStatus": _currentUserStatus,
          "currentUserDbase": currentUserDbase
        }),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          setState(() {
            _projectList = (result['data'] as List)
                .map((item) => ProjectLaporan.fromJson(item))
                .toList();
            _filteredList = _projectList;
            _isLoading = false;
          });
        } else {
          throw Exception(result['message']);
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading laporan: $e');
      _showSnackBar('Gagal memuat data: $e', Colors.red);
      setState(() => _isLoading = false);
    }
  }

  void _filterProjects(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredList = _projectList;
      } else {
        _filteredList = _projectList.where((project) {
          final nomor = project.pjNomor.toLowerCase();
          final customer = project.customerNama.toLowerCase();
          final searchLower = query.toLowerCase();
          return nomor.contains(searchLower) || customer.contains(searchLower);
        }).toList();
      }
    });
  }

  Future<void> _postingProjects() async {
    if (_startDateController.text.isEmpty || _endDateController.text.isEmpty) {
      _showSnackBar('Harap isi tanggal mulai dan akhir', Colors.orange);
      return;
    }

    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Konfirmasi Posting'),
        content: Text(
          'Anda akan memproses semua project OPEN dari '
              '${_startDateController.text} hingga ${_endDateController.text}.\n\n'
              'Project yang memiliki order akan diubah menjadi ORDER.\n'
              'Proses ini mungkin membutuhkan beberapa saat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
            ),
            child: Text('Lanjutkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_primaryColor),
                strokeWidth: 3,
              ),
              SizedBox(height: 16),
              Text(
                'Memproses posting project...',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Harap tunggu, proses mungkin memakan waktu beberapa saat',
                style: TextStyle(
                  fontSize: 11,
                  color: _textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final prefs = await SharedPreferences.getInstance();

      final requestData = {
        "startDate": _startDateController.text,
        "endDate": _endDateController.text,
        "currentUser": _currentUser,
        "currentUserStatus": _currentUserStatus,
        "currentUserDbase": prefs.getString('dbase'),
      };

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/project/posting'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestData),
      ).timeout(Duration(seconds: 120));

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result['success'] == true) {
          final data = result['data'];
          final total = data['totalProjects'];
          final updated = data['updatedProjects'];

          await showDialog(
            context: context,
            builder: (context) => Dialog(
              child: Container(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle, color: _successColor),
                        SizedBox(width: 8),
                        Text(
                          'Posting Berhasil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Hasil Posting:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 12),
                    _buildSimpleStatRow(
                      'Total Project Diproses',
                      total.toString(),
                      Icons.list,
                      _primaryColor,
                    ),
                    SizedBox(height: 8),
                    _buildSimpleStatRow(
                      'Berhasil Diupdate',
                      updated.toString(),
                      Icons.check,
                      _successColor,
                    ),
                    SizedBox(height: 8),
                    _buildSimpleStatRow(
                      'Tidak Diupdate',
                      (total - updated).toString(),
                      Icons.close,
                      _errorColor,
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _loadLaporan();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text('Tutup & Refresh Data'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else {
          _showSnackBar('Posting gagal: ${result['message']}', Colors.red);
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } on TimeoutException catch (_) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      _showSnackBar('Timeout: Proses posting terlalu lama', Colors.red);
    } catch (e) {
      print('Error posting projects: $e');

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      _showSnackBar('Gagal melakukan posting: ${e.toString()}', Colors.red);
    }
  }

  Widget _buildSimpleStatRow(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _toggleExpand(int index) {
    setState(() {
      _expandedStates[index] = !(_expandedStates[index] ?? false);
    });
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

  void _navigateToDetail(String pjNomor, String customerNama) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProjectDetailScreen(
          pjNomor: pjNomor,
          customerNama: customerNama,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          _buildHeader(),

          _buildFilterSection(),

          if (_projectList.isNotEmpty) _buildSearchBar(),

          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredList.isEmpty
                ? _buildEmptyState()
                : _buildProjectList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: _primaryColor,
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.assessment,
                    color: Colors.white, size: 20),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Laporan Project",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: _postingProjects,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.send, size: 12, color: _primaryColor),
                      SizedBox(width: 4),
                      Text(
                        'POSTING',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: _primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
          border: Border.all(color: _borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            Row(
              children: [
                Icon(Icons.filter_list,
                    size: 14, color: _primaryColor),
                SizedBox(width: 6),
                Text(
                  'Filter Laporan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    controller: _startDateController,
                    label: 'Dari Tanggal',
                    onTap: () => _showDatePicker(_startDateController),
                  ),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: _buildDateField(
                    controller: _endDateController,
                    label: 'Sampai Tanggal',
                    onTap: () => _showDatePicker(_endDateController),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: _buildDropdownField(
                    label: 'Status',
                    value: _selectedStatus,
                    items: [
                      DropdownMenuItem(value: 'ALL', child: Text('Semua Status', style: TextStyle(fontSize: 12))),
                      DropdownMenuItem(value: 'OPEN', child: Text('OPEN', style: TextStyle(fontSize: 12))),
                      DropdownMenuItem(value: 'CLOSED', child: Text('CLOSED', style: TextStyle(fontSize: 12))),
                    ],
                    onChanged: (value) => setState(() => _selectedStatus = value!),
                  ),
                ),
                if (_currentUserStatus == 99) SizedBox(width: 6),
                if (_currentUserStatus == 99)
                  Expanded(
                    child: _buildUserDropdown(),
                  ),
              ],
            ),
            SizedBox(height: 12),

            ElevatedButton(
              onPressed: _loadLaporan,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              child: _isLoading
                  ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 14),
                  SizedBox(width: 6),
                  Text('Tampilkan', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: _textSecondary),
        ),
        SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 36,
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _primaryLight,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: _primaryColor),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    controller.text,
                    style: TextStyle(fontSize: 12, color: _textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: _textSecondary)),
        SizedBox(height: 4),
        Container(
          height: 36,
          padding: EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _primaryLight,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: Icon(Icons.arrow_drop_down, size: 18, color: _primaryColor),
              style: TextStyle(fontSize: 12, color: _textPrimary),
              dropdownColor: _cardColor,
              borderRadius: BorderRadius.circular(6),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserDropdown() {
    final dropdownItems = [
      DropdownMenuItem<String?>(
        value: 'ALL',
        child: Text('Semua Marketing', style: TextStyle(fontSize: 12)),
      ),
    ];

    for (var user in _userList) {
      final value = user['pj_user'];
      final display = user['display'] ?? value;

      if (value != 'ALL') {
        dropdownItems.add(
          DropdownMenuItem<String?>(
            value: value,
            child: Text(display, style: TextStyle(fontSize: 12)),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Marketing', style: TextStyle(fontSize: 10, color: _textSecondary)),
        SizedBox(height: 4),
        Container(
          height: 36,
          padding: EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _primaryLight,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _borderColor),
          ),
          child: _isLoadingUsers
              ? Center(
            child: SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _primaryColor,
              ),
            ),
          )
              : DropdownButtonHideUnderline(
            child: DropdownButton<String?>(
              value: _selectedUser,
              isExpanded: true,
              icon: Icon(Icons.arrow_drop_down, size: 18, color: _primaryColor),
              style: TextStyle(fontSize: 12, color: _textPrimary),
              dropdownColor: _cardColor,
              borderRadius: BorderRadius.circular(6),
              items: dropdownItems,
              onChanged: (value) {
                setState(() => _selectedUser = value);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(Icons.search, color: _primaryColor, size: 16),
            ),
            SizedBox(width: 8),

            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: TextStyle(
                    fontSize: 12,
                    color: _textPrimary,
                    height: 1.0,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Cari nomor project atau customer...',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: _textSecondary,
                      height: 1.0,
                    ),
                    border: InputBorder.none,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.clear, size: 14, color: _textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        _filterProjects('');
                      },
                      padding: EdgeInsets.all(4),
                    )
                        : null,
                  ),
                  onChanged: _filterProjects,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: _filteredList.length,
      itemBuilder: (context, index) {
        final project = _filteredList[index];
        final isExpanded = _expandedStates[index] ?? false;
        return _buildExpandableProjectCard(project, index, isExpanded);
      },
    );
  }

  Widget _buildExpandableProjectCard(ProjectLaporan project, int index, bool isExpanded) {
    return Container(
      margin: EdgeInsets.only(bottom: 6),
      child: Material(
        color: _cardColor,
        borderRadius: BorderRadius.circular(8),
        elevation: 0.5,
        child: InkWell(
          onTap: () => _toggleExpand(index),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: project.pjStatus == 'OPEN'
                            ? _openColor.withOpacity(0.1)
                            : _closedColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: project.pjStatus == 'OPEN'
                              ? _openColor
                              : _closedColor,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        project.pjStatus,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: project.pjStatus == 'OPEN'
                              ? _openColor
                              : _closedColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        project.pjNomor,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                      color: _primaryColor,
                    ),
                  ],
                ),
                SizedBox(height: 6),

                Text(
                  project.customerNama,
                  style: TextStyle(
                    fontSize: 11,
                    color: _textSecondary,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6),

                Row(
                  children: [
                    Icon(Icons.person_outline, size: 10, color: _textSecondary),
                    SizedBox(width: 4),
                    Text(
                      project.pjUser,
                      style: TextStyle(fontSize: 10, color: _textSecondary),
                    ),
                    Spacer(),
                    Icon(Icons.calendar_today, size: 10, color: _textSecondary),
                    SizedBox(width: 4),
                    Text(
                      project.pjTanggalFormat,
                      style: TextStyle(fontSize: 10, color: _textSecondary),
                    ),
                  ],
                ),

                if (isExpanded) ...[
                  SizedBox(height: 8),
                  Divider(color: _borderColor, height: 1),
                  SizedBox(height: 8),

                  _buildExpandedRow(
                    icon: Icons.category_outlined,
                    label: 'Group Produk:',
                    value: project.namaGrouppf ?? '-',
                  ),

                  SizedBox(height: 6),

                  _buildExpandedRow(
                    icon: Icons.assignment_turned_in_outlined,
                    label: 'Hasil:',
                    value: project.pjHasil ?? '-',
                    valueColor: _getHasilColor(project.pjHasil),
                  ),

                  SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _navigateToDetail(
                          project.pjNomor, project.customerNama),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor.withOpacity(0.1),
                        foregroundColor: _primaryColor,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.visibility, size: 12),
                          SizedBox(width: 6),
                          Text('Lihat Detail Lengkap',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 10, color: _primaryColor),
                      SizedBox(width: 4),
                      Text(
                        'Tap untuk info lengkap',
                        style: TextStyle(
                          fontSize: 9,
                          color: _primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 12, color: _textSecondary),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  color: valueColor ?? _textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _primaryColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Memuat data...',
            style: TextStyle(
              fontSize: 12,
              color: _textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _primaryLight,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.assignment_outlined,
                size: 28,
                color: _primaryColor,
              ),
            ),
            SizedBox(height: 12),
            Text(
              _searchController.text.isEmpty
                  ? 'Belum ada data project'
                  : 'Project tidak ditemukan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: 6),
            Text(
              _searchController.text.isEmpty
                  ? 'Gunakan filter di atas untuk memuat data'
                  : 'Coba kata kunci pencarian lain',
              style: TextStyle(
                fontSize: 11,
                color: _textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: _textSecondary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getHasilColor(String? hasil) {
    if (hasil == null || hasil.isEmpty) return _textSecondary;
    if (hasil == 'ORDER') return _successColor;
    if (hasil == 'FAILED') return _errorColor;
    return _textSecondary;
  }
}

class ProjectLaporan {
  final String pjNomor;
  final String pjTanggalFormat;
  final String pjUser;
  final String customerNama;
  final String pjStatus;
  final String? namaGrouppf;
  final String? pjHasil;

  ProjectLaporan({
    required this.pjNomor,
    required this.pjTanggalFormat,
    required this.pjUser,
    required this.customerNama,
    required this.pjStatus,
    this.namaGrouppf,
    this.pjHasil,
  });

  factory ProjectLaporan.fromJson(Map<String, dynamic> json) {
    return ProjectLaporan(
      pjNomor: json['pj_nomor'] ?? '',
      pjTanggalFormat: json['pj_tanggal_format'] ?? '',
      pjUser: json['pj_user'] ?? '',
      customerNama: json['customer_nama'] ?? '',
      pjStatus: json['pj_status'] ?? '',
      namaGrouppf: json['nama_grouppf'],
      pjHasil: json['pj_hasil'],
    );
  }
}