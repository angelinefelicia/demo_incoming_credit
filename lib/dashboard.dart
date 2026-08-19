import 'package:demo_incoming_credit/incoming_credit.dart';
import 'package:demo_incoming_credit/login.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedMenu = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        child: Row(
          children: [
            _buildSidebar(),

            Expanded(
              child: Column(
                children: [
                  // _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPageHeader(),
                          const SizedBox(height: 28),

                          _buildSummaryCards(),
                          const SizedBox(height: 28),

                          _buildDashboardCharts(),
                          const SizedBox(height: 28),

                          _buildRecentTransactions(),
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
                        overflow: TextOverflow.ellipsis,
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

          // Dashboard
          _sidebarItem(
            index: 0,
            icon: Icons.grid_view_rounded,
            title: 'Dashboard',
          ),

          // Incoming Credit
          _sidebarItem(
            index: 1,
            icon: Icons.swap_vert_rounded,
            title: 'Incoming Credit',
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
    required int index,
    required IconData icon,
    required String title,
  }) {
    final isSelected = selectedMenu == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (index == 0) {
            // Dashboard
            setState(() {
              selectedMenu = 0;
            });
          } else if (index == 1) {
            // Incoming Credit
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const IncomingCreditPage()),
            );
          }
        },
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

  // Widget _buildTopBar() {
  //   return Container(
  //     height: 72,
  //     padding: const EdgeInsets.symmetric(horizontal: 32),
  //     decoration: const BoxDecoration(
  //       color: Colors.white,
  //       border: Border(bottom: BorderSide(color: Color(0xFFEAECF0))),
  //     ),
  //     child: Row(
  //       children: [
  //         const Spacer(),
  //         IconButton(
  //           tooltip: 'Notifications',
  //           onPressed: () {},
  //           icon: const Badge(
  //             smallSize: 8,
  //             child: Icon(
  //               Icons.notifications_none_rounded,
  //               color: Color(0xFF667085),
  //             ),
  //           ),
  //         ),
  //         const SizedBox(width: 12),
  //         const CircleAvatar(
  //           radius: 18,
  //           backgroundColor: Color(0xFFEAF2FF),
  //           child: Text(
  //             'A',
  //             style: TextStyle(
  //               color: Color(0xFF1F63C6),
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildPageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF101828),
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Overview of incoming credit transactions',
                style: TextStyle(fontSize: 14, color: Color(0xFF667085)),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0xFFEAECF0)),
          ),
          child: const Row(
            children: [
              Icon(Icons.schedule_rounded, size: 17, color: Color(0xFF667085)),
              SizedBox(width: 8),
              Text(
                'Last updated: 14 Aug 2026 • 14:30',
                style: TextStyle(fontSize: 12, color: Color(0xFF667085)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.download_for_offline_outlined,
            iconColor: const Color(0xFF1F63C6),
            iconBackground: const Color(0xFFEAF2FF),
            title: 'Total Incoming Credit',
            value: '2,000',
            subtitle: 'Total transactions recorded',
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: _summaryCard(
            icon: Icons.account_balance_wallet_outlined,
            iconColor: const Color(0xFF087F5B),
            iconBackground: const Color(0xFFE7F8F0),
            title: 'Total Amount',
            value: 'Rp 24.8 B',
            subtitle: 'Total incoming credit amount',
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: _summaryCard(
            icon: Icons.today_outlined,
            iconColor: const Color(0xFF7F56D9),
            iconBackground: const Color(0xFFF4F0FF),
            title: "Today's Incoming",
            value: '156',
            subtitle: 'Transactions received today',
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: _summaryCard(
            icon: Icons.verified_outlined,
            iconColor: const Color(0xFF16A34A),
            iconBackground: const Color(0xFFECFDF3),
            title: 'Success Rate',
            value: '96.5%',
            subtitle: 'Successful transactions',
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),

          const SizedBox(height: 18),

          Text(
            title,
            style: const TextStyle(fontSize: 13, color: Color(0xFF667085)),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF101828),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF98A2B3)),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCharts() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Container(
            height: 370,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEAECF0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Incoming Credit Overview',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101828),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Incoming credit transactions over the last 7 days',
                  style: TextStyle(fontSize: 12, color: Color(0xFF667085)),
                ),
                const SizedBox(height: 24),

                Expanded(
                  child: CustomPaint(
                    painter: DashboardChartPainter(),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          flex: 2,
          child: Container(
            height: 370,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEAECF0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Transaction Status',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101828),
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Current transaction distribution',
                  style: TextStyle(fontSize: 12, color: Color(0xFF667085)),
                ),

                const SizedBox(height: 25),

                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomPaint(
                          painter: DonutChartPainter(),
                          child: const SizedBox.expand(),
                        ),
                      ),

                      const SizedBox(width: 20),

                      const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatusItem(
                            color: Color(0xFF16A34A),
                            title: 'Success',
                            value: '1,850',
                          ),
                          SizedBox(height: 22),
                          _StatusItem(
                            color: Color(0xFFF59E0B),
                            title: 'Pending',
                            value: '100',
                          ),
                          SizedBox(height: 22),
                          _StatusItem(
                            color: Color(0xFFEF4444),
                            title: 'Failed',
                            value: '50',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTransactions() {
    final transactions = [
      [
        '14 Aug 2026',
        'TRX-000001',
        'REF-20260814-001',
        'Rp 25,000,000',
        'Success',
      ],
      [
        '14 Aug 2026',
        'TRX-000002',
        'REF-20260814-002',
        'Rp 15,500,000',
        'Success',
      ],
      [
        '14 Aug 2026',
        'TRX-000003',
        'REF-20260814-003',
        'Rp 8,750,000',
        'Pending',
      ],
      [
        '14 Aug 2026',
        'TRX-000004',
        'REF-20260814-004',
        'Rp 12,000,000',
        'Success',
      ],
      [
        '13 Aug 2026',
        'TRX-000005',
        'REF-20260813-005',
        'Rp 5,500,000',
        'Failed',
      ],
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: Column(
        children: [
          // HEADER
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Incoming Credit',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101828),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Latest incoming credit transactions',
                      style: TextStyle(fontSize: 12, color: Color(0xFF667085)),
                    ),
                  ],
                ),
              ),

              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const IncomingCreditPage(),
                    ),
                  );
                },
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('View All'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // TABLE
          SizedBox(
            width: double.infinity,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              columnSpacing: 35,
              horizontalMargin: 16,
              headingTextStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475467),
              ),
              dataTextStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF344054),
              ),
              columns: const [
                DataColumn(label: Text('DATE')),
                DataColumn(label: Text('TRANSACTION ID')),
                DataColumn(label: Text('REFERENCE NO.')),
                DataColumn(label: Text('AMOUNT')),
                DataColumn(label: Text('STATUS')),
              ],
              rows: transactions.map((transaction) {
                return DataRow(
                  cells: [
                    DataCell(Text(transaction[0])),
                    DataCell(
                      Text(
                        transaction[1],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(Text(transaction[2])),
                    DataCell(Text(transaction[3])),
                    DataCell(_statusBadge(transaction[4])),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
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

    return Container(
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
    );
  }
}

class _StatusItem extends StatelessWidget {
  final Color color;
  final String title;
  final String value;

  const _StatusItem({
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Color(0xFF667085)),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF101828),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class DashboardChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFEAECF0)
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = const Color(0xFF1F63C6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = const Color(0xFF1F63C6)
      ..style = PaintingStyle.fill;

    // Grid horizontal
    for (int i = 1; i <= 4; i++) {
      final y = size.height * i / 5;

      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Dummy chart points
    final points = [
      Offset(size.width * 0.05, size.height * 0.72),
      Offset(size.width * 0.20, size.height * 0.58),
      Offset(size.width * 0.35, size.height * 0.63),
      Offset(size.width * 0.50, size.height * 0.35),
      Offset(size.width * 0.65, size.height * 0.43),
      Offset(size.width * 0.80, size.height * 0.18),
      Offset(size.width * 0.95, size.height * 0.28),
    ];

    final path = Path();

    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, linePaint);

    for (final point in points) {
      canvas.drawCircle(point, 5, pointPaint);

      canvas.drawCircle(point, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DonutChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = size.width < size.height
        ? size.width / 2.5
        : size.height / 2.5;

    final rect = Rect.fromCircle(center: center, radius: radius);

    const strokeWidth = 18.0;

    final successPaint = Paint()
      ..color = const Color(0xFF16A34A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final pendingPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final failedPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -1.5708;

    final successAngle = 5.65;
    final pendingAngle = 0.31;
    final failedAngle = 0.16;

    canvas.drawArc(rect, startAngle, successAngle, false, successPaint);

    canvas.drawArc(
      rect,
      startAngle + successAngle + 0.08,
      pendingAngle,
      false,
      pendingPaint,
    );

    canvas.drawArc(
      rect,
      startAngle + successAngle + pendingAngle + 0.16,
      failedAngle,
      false,
      failedPaint,
    );

    // Center text
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '2,000',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF101828),
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
