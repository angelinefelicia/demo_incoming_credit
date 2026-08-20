import 'dart:convert';
import 'dart:html' as html;

import 'package:demo_incoming_credit/dashboard.dart';
import 'package:demo_incoming_credit/login.dart';
import 'package:flutter/material.dart';

class IncomingCreditPage extends StatefulWidget {
  const IncomingCreditPage({super.key});

  @override
  State<IncomingCreditPage> createState() => _IncomingCreditPageState();
}

class _IncomingCreditPageState extends State<IncomingCreditPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _dateFromController = TextEditingController();
  final TextEditingController _dateToController = TextEditingController();

  late final List<List<dynamic>> _allData;
  List<List<dynamic>> _filteredData = [];

  DateTime? _dateFrom;
  DateTime? _dateTo;

  int _currentPage = 1;
  final int _rowsPerPage = 20;
  int selectedMenu = 1;

  @override
  void initState() {
    super.initState();

    _allData = List.generate(2000, (index) {
      final number = (index + 1).toString().padLeft(6, '0');
      final day = (index % 28) + 1;
      final month = ((index ~/ 28) % 12) + 1;
      final year = 2026;

      final date = DateTime(year, month, day);

      final referenceNumber =
          'REF-${year}${month.toString().padLeft(2, '0')}${day.toString().padLeft(2, '0')}-$number';

      final amount = 1000000 + ((index * 731543) % 90000000);

      return [
        'TRX-$number',
        referenceNumber,
        date,
        'Rp ${_formatNumber(amount)}',
        'Success',
      ];
    });

    _filteredData = List.from(_allData);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dateFromController.dispose();
    _dateToController.dispose();
    super.dispose();
  }

  String _formatNumber(int number) {
    final value = number.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      final remaining = value.length - i;

      buffer.write(value[i]);

      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }

    return buffer.toString();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _applyFilters() {
    final keyword = _searchController.text.trim().toLowerCase();

    setState(() {
      _currentPage = 1;

      _filteredData = _allData.where((row) {
        final transactionId = row[0].toString().toLowerCase();
        final referenceNumber = row[1].toString().toLowerCase();
        final transactionDate = row[2] as DateTime;
        final amount = row[3].toString().toLowerCase();
        final status = row[4].toString().toLowerCase();

        final matchesSearch =
            keyword.isEmpty ||
            transactionId.contains(keyword) ||
            referenceNumber.contains(keyword) ||
            _formatDate(transactionDate).toLowerCase().contains(keyword) ||
            amount.contains(keyword) ||
            status.contains(keyword);

        final normalizedTransactionDate = DateTime(
          transactionDate.year,
          transactionDate.month,
          transactionDate.day,
        );

        final matchesDateFrom =
            _dateFrom == null ||
            !normalizedTransactionDate.isBefore(
              DateTime(_dateFrom!.year, _dateFrom!.month, _dateFrom!.day),
            );

        final matchesDateTo =
            _dateTo == null ||
            !normalizedTransactionDate.isAfter(
              DateTime(_dateTo!.year, _dateTo!.month, _dateTo!.day),
            );

        return matchesSearch && matchesDateFrom && matchesDateTo;
      }).toList();
    });
  }

  Future<void> _selectDateFrom() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateFrom ?? DateTime(2026, 1, 1),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selectedDate != null) {
      setState(() {
        _dateFrom = selectedDate;
        _dateFromController.text = _formatDate(selectedDate);
      });

      _applyFilters();
    }
  }

  Future<void> _selectDateTo() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateTo ?? _dateFrom ?? DateTime(2026, 12, 31),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selectedDate != null) {
      setState(() {
        _dateTo = selectedDate;
        _dateToController.text = _formatDate(selectedDate);
      });

      _applyFilters();
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _dateFromController.clear();
      _dateToController.clear();

      _dateFrom = null;
      _dateTo = null;

      _filteredData = List.from(_allData);
      _currentPage = 1;
    });
  }

  void _exportData() {
    final buffer = StringBuffer();

    buffer.writeln(
      'TRANSACTION ID|REFERENCE NO.|TRANSACTION DATE|AMOUNT|STATUS',
    );

    for (final row in _filteredData) {
      final date = row[2] as DateTime;

      buffer.writeln(
        '${row[0]}|${row[1]}|${_formatDate(date)}|${row[3]}|${row[4]}',
      );
    }

    final bytes = utf8.encode(buffer.toString());

    final blob = html.Blob([bytes], 'text/plain;charset=utf-8');

    final url = html.Url.createObjectUrlFromBlob(blob);

    html.AnchorElement(href: url)
      ..setAttribute('download', 'incoming_credit.txt')
      ..click();

    html.Url.revokeObjectUrl(url);
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'Create Incoming Credit',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF101828),
            ),
          ),
          content: const Text(
            'This is a dummy feature for demonstration purposes.',
            style: TextStyle(color: Color(0xFF667085)),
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

  @override
  Widget build(BuildContext context) {
    final totalPages = _filteredData.isEmpty
        ? 1
        : (_filteredData.length / _rowsPerPage).ceil();

    if (_currentPage > totalPages) {
      _currentPage = totalPages;
    }

    final startIndex = _filteredData.isEmpty
        ? 0
        : (_currentPage - 1) * _rowsPerPage;

    final endIndex = _filteredData.isEmpty
        ? 0
        : (_currentPage * _rowsPerPage > _filteredData.length
              ? _filteredData.length
              : _currentPage * _rowsPerPage);

    final pageData = _filteredData.isEmpty
        ? <List<dynamic>>[]
        : _filteredData.sublist(startIndex, endIndex);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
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
                    'Manage and monitor incoming credit transactions.',
                    style: TextStyle(fontSize: 14, color: Color(0xFF667085)),
                  ),
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.28,
                            height: 46,
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => _applyFilters(),
                              decoration: InputDecoration(
                                hintText: 'Search...',
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  size: 21,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D5DD),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D5DD),
                                  ),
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
                          const SizedBox(width: 24),
                          SizedBox(
                            width: 165,
                            height: 46,
                            child: TextField(
                              controller: _dateFromController,
                              readOnly: true,
                              onTap: _selectDateFrom,
                              decoration: InputDecoration(
                                hintText: 'Date From',
                                prefixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                                suffixIcon: _dateFrom != null
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _dateFrom = null;
                                            _dateFromController.clear();
                                          });
                                          _applyFilters();
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D5DD),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D5DD),
                                  ),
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
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '-',
                              style: TextStyle(
                                fontSize: 18,
                                color: Color(0xFF667085),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 165,
                            height: 46,
                            child: TextField(
                              controller: _dateToController,
                              readOnly: true,
                              onTap: _selectDateTo,
                              decoration: InputDecoration(
                                hintText: 'Date To',
                                prefixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                                suffixIcon: _dateTo != null
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _dateTo = null;
                                            _dateToController.clear();
                                          });
                                          _applyFilters();
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D5DD),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D5DD),
                                  ),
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
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.refresh_rounded, size: 19),
                            label: const Text('Clear'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(95, 46),
                              foregroundColor: const Color(0xFFD92D20),
                              side: const BorderSide(color: Color(0xFFD92D20)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _exportData,
                            icon: const Icon(Icons.download_rounded, size: 19),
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
                            icon: const Icon(Icons.add_rounded, size: 20),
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

                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFEAECF0)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              border: Border(
                                bottom: BorderSide(color: Color(0xFFEAECF0)),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  flex: 12,
                                  child: Text(
                                    'TRANSACTION ID',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475467),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 16,
                                  child: Text(
                                    'REFERENCE NO.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475467),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 14,
                                  child: Text(
                                    'TRANSACTION DATE',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475467),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 12,
                                  child: Text(
                                    'AMOUNT',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475467),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 9,
                                  child: Text(
                                    'STATUS',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475467),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: pageData.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No data found',
                                      style: TextStyle(
                                        color: Color(0xFF667085),
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: pageData.length,
                                    itemBuilder: (context, index) {
                                      final row = pageData[index];
                                      final transactionDate =
                                          row[2] as DateTime;

                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 14,
                                        ),
                                        decoration: const BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Color(0xFFEAECF0),
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 12,
                                              child: Text(
                                                row[0],
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF1F63C6),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 16,
                                              child: Text(
                                                row[1],
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF475467),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 14,
                                              child: Text(
                                                _formatDate(transactionDate),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF475467),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 12,
                                              child: Text(
                                                row[3],
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF475467),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 9,
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 9,
                                                        vertical: 5,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFECFDF3,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    row[4],
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Color(0xFF027A48),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEAECF0)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _filteredData.isEmpty
                              ? 'Showing 0 of 0 records'
                              : 'Showing ${startIndex + 1}-$endIndex of ${_filteredData.length} records',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF667085),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: _currentPage > 1
                              ? () {
                                  setState(() {
                                    _currentPage--;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Text(
                          'Page $_currentPage of $totalPages',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF344054),
                          ),
                        ),
                        IconButton(
                          onPressed: _currentPage < totalPages
                              ? () {
                                  setState(() {
                                    _currentPage++;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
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

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 28),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_rounded,
                  color: Color(0xFF1F63C6),
                  size: 30,
                ),
                SizedBox(width: 12),
                Text(
                  'Incoming Credit',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF344054),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 35),
          _sidebarItem(
            index: 0,
            icon: Icons.grid_view_rounded,
            title: 'Dashboard',
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardPage()),
              );
            },
          ),
          _sidebarItem(
            index: 1,
            icon: Icons.account_balance_wallet_outlined,
            title: 'Incoming Credit',
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const IncomingCreditPage()),
              );
            },
          ),
          const Spacer(),
          const Divider(color: Color(0xFFEAECF0), height: 1),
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
    required int index,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isSelected = selectedMenu == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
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
}
