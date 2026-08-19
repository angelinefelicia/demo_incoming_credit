import 'dart:convert';
import 'dart:math';

import 'package:demo_incoming_credit/dashboard.dart';
import 'package:demo_incoming_credit/login.dart';
import 'package:flutter/material.dart';
import 'package:universal_html/html.dart' as html;

class IncomingCreditPage extends StatefulWidget {
  const IncomingCreditPage({super.key});

  @override
  State<IncomingCreditPage> createState() => _IncomingCreditPageState();
}

class _IncomingCreditPageState extends State<IncomingCreditPage> {
  final TextEditingController _searchController = TextEditingController();

  late List<IncomingCreditData> allData;
  List<IncomingCreditData> filteredData = [];

  int currentPage = 1;
  final int rowsPerPage = 20;

  @override
  void initState() {
    super.initState();

    allData = _generateDummyData();
    filteredData = List.from(allData);

    _searchController.addListener(_filterData);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<IncomingCreditData> _generateDummyData() {
    final random = Random(12345);

    return List.generate(2000, (index) {
      final number = index + 1;

      final date = DateTime(
        2026,
        8,
        1 + (index % 14),
        8 + (index % 10),
        random.nextInt(60),
      );

      String status;

      // Dibikin mayoritas Success
      if (index < 1850) {
        status = 'Success';
      } else if (index < 1950) {
        status = 'Pending';
      } else {
        status = 'Failed';
      }

      final amount = 1000000 + random.nextInt(100000000);

      return IncomingCreditData(
        transactionId: 'TRX-${number.toString().padLeft(6, '0')}',
        referenceNo:
            'REF-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}-${number.toString().padLeft(6, '0')}',
        transactionDate: date,
        amount: amount,
        status: status,
      );
    });
  }

  void _filterData() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      currentPage = 1;

      if (query.isEmpty) {
        filteredData = List.from(allData);
        return;
      }

      filteredData = allData.where((item) {
        return item.transactionId.toLowerCase().contains(query) ||
            item.referenceNo.toLowerCase().contains(query) ||
            item.status.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _exportData() {
    final buffer = StringBuffer();

    // Header
    buffer.writeln(
      'Transaction ID|Reference No.|Transaction Date|Amount|Status',
    );

    // Data
    for (final item in filteredData) {
      buffer.writeln(
        '${item.transactionId}'
        '|${item.referenceNo}'
        '|${_formatDate(item.transactionDate)}'
        '|${item.amount}'
        '|${item.status}',
      );
    }

    final bytes = utf8.encode(buffer.toString());

    final blob = html.Blob([bytes], 'text/plain;charset=utf-8');

    final url = html.Url.createObjectUrlFromBlob(blob);

    final anchor = html.AnchorElement(href: url)
      ..setAttribute(
        'download',
        'incoming_credit_${DateTime.now().millisecondsSinceEpoch}.txt',
      )
      ..click();

    html.Url.revokeObjectUrl(url);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${filteredData.length} records successfully exported.'),
        backgroundColor: const Color(0xFF027A48),
      ),
    );
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Create Incoming Credit'),
          content: const Text(
            'This feature is available for demonstration purposes only.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatAmount(int amount) {
    final value = amount.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) {
        buffer.write('.');
      }

      buffer.write(value[i]);
    }

    return 'Rp $buffer';
  }

  Widget _statusBadge(String status) {
    Color background;
    Color textColor;

    switch (status) {
      case 'Success':
        background = const Color(0xFFECFDF3);
        textColor = const Color(0xFF027A48);
        break;

      case 'Pending':
        background = const Color(0xFFFFFAEB);
        textColor = const Color(0xFFB54708);
        break;

      default:
        background = const Color(0xFFFFF1F0);
        textColor = const Color(0xFFD92D20);
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (filteredData.length / rowsPerPage).ceil();

    final safeCurrentPage = totalPages == 0
        ? 1
        : currentPage.clamp(1, totalPages);

    final startIndex = (safeCurrentPage - 1) * rowsPerPage;

    final endIndex = min(startIndex + rowsPerPage, filteredData.length);

    final currentData = filteredData.isEmpty
        ? <IncomingCreditData>[]
        : filteredData.sublist(startIndex, endIndex);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        child: Row(
          children: [
            _buildSidebar(),

            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),

                          const SizedBox(height: 28),

                          _buildTable(currentData),

                          const SizedBox(height: 20),

                          _buildPagination(
                            totalPages,
                            safeCurrentPage,
                            startIndex,
                            endIndex,
                          ),
                        ],
                      ),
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

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Color(0xFF1F63C6),
                    size: 27,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Incoming Credit',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xFF16325C),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Management System',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF98A2B3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFEAECF0)),

          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MENU',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Color(0xFF98A2B3),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          _sidebarItem(
            icon: Icons.grid_view_rounded,
            title: 'Dashboard',
            isSelected: false,
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardPage()),
              );
            },
          ),

          _sidebarItem(
            icon: Icons.swap_vert_rounded,
            title: 'Incoming Credit',
            isSelected: true,
            onTap: () {},
          ),

          const Spacer(),

          const Divider(height: 1, color: Color(0xFFEAECF0)),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 21,
                  backgroundColor: Color(0xFF1F63C6),
                  child: Text(
                    'A',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF344054),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Administrator',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF98A2B3),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Logout',
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    );
                  },
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFF667085),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEAF2FF) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 21,
                color: isSelected
                    ? const Color(0xFF1F63C6)
                    : const Color(0xFF667085),
              ),
              const SizedBox(width: 13),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF1F63C6)
                      : const Color(0xFF475467),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Incoming Credit',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF101828),
          ),
        ),

        const SizedBox(height: 7),

        const Text(
          'Manage and monitor incoming credit transactions',
          style: TextStyle(fontSize: 14, color: Color(0xFF667085)),
        ),

        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.35,
              height: 46,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 21),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF1F63C6),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _exportData,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Export'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(105, 46),
                    foregroundColor: const Color(0xFF1F63C6),
                    side: const BorderSide(color: Color(0xFF1F63C6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                ElevatedButton.icon(
                  onPressed: _showCreateDialog,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(110, 46),
                    backgroundColor: const Color(0xFF1F63C6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTable(List<IncomingCreditData> currentData) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEAECF0)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFFF9FAFB),
                  ),

                  // Biar DataTable menggunakan seluruh lebar
                  columnSpacing: 0,
                  horizontalMargin: 0,

                  headingTextStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: Color(0xFF475467),
                  ),

                  dataTextStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF344054),
                  ),

                  columns: [
                    DataColumn(
                      label: SizedBox(
                        width: constraints.maxWidth * 0.20,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 24),
                          child: Text('TRANSACTION ID'),
                        ),
                      ),
                    ),

                    DataColumn(
                      label: SizedBox(
                        width: constraints.maxWidth * 0.25,
                        child: const Text('REFERENCE NO.'),
                      ),
                    ),

                    DataColumn(
                      label: SizedBox(
                        width: constraints.maxWidth * 0.18,
                        child: const Text('TRANSACTION DATE'),
                      ),
                    ),

                    DataColumn(
                      label: SizedBox(
                        width: constraints.maxWidth * 0.20,
                        child: const Text('AMOUNT'),
                      ),
                    ),

                    DataColumn(
                      label: SizedBox(
                        width: constraints.maxWidth * 0.17,
                        child: const Text('STATUS'),
                      ),
                    ),
                  ],

                  rows: currentData.map((item) {
                    return DataRow(
                      cells: [
                        DataCell(
                          SizedBox(
                            width: constraints.maxWidth * 0.20,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 24),
                              child: Text(
                                item.transactionId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F63C6),
                                ),
                              ),
                            ),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: constraints.maxWidth * 0.25,
                            child: Text(item.referenceNo),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: constraints.maxWidth * 0.18,
                            child: Text(_formatDate(item.transactionDate)),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: constraints.maxWidth * 0.20,
                            child: Text(
                              _formatAmount(item.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),

                        DataCell(
                          SizedBox(
                            width: constraints.maxWidth * 0.17,
                            child: _statusBadge(item.status),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPagination(
    int totalPages,
    int safeCurrentPage,
    int startIndex,
    int endIndex,
  ) {
    return Row(
      children: [
        Text(
          filteredData.isEmpty
              ? 'Showing 0 records'
              : 'Showing ${startIndex + 1}–$endIndex of ${filteredData.length} records',
          style: const TextStyle(fontSize: 13, color: Color(0xFF667085)),
        ),

        const Spacer(),

        OutlinedButton(
          onPressed: safeCurrentPage > 1
              ? () {
                  setState(() {
                    currentPage--;
                  });
                }
              : null,
          child: const Text('Previous'),
        ),

        const SizedBox(width: 8),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$safeCurrentPage / $totalPages',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F63C6),
            ),
          ),
        ),

        const SizedBox(width: 8),

        OutlinedButton(
          onPressed: safeCurrentPage < totalPages && totalPages > 0
              ? () {
                  setState(() {
                    currentPage++;
                  });
                }
              : null,
          child: const Text('Next'),
        ),
      ],
    );
  }
}

class IncomingCreditData {
  final String transactionId;
  final String referenceNo;
  final DateTime transactionDate;
  final int amount;
  final String status;

  IncomingCreditData({
    required this.transactionId,
    required this.referenceNo,
    required this.transactionDate,
    required this.amount,
    required this.status,
  });
}
