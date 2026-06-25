import 'package:expense_tracking_app/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'profile.dart';
import 'add_expense.dart';

enum FilterPeriod { thisMonth, thisYear }

class ExpensePageUi extends StatefulWidget {
  const ExpensePageUi({super.key});

  @override
  State<ExpensePageUi> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePageUi> {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  // ✅ Filter state — controls all streams on the page
  FilterPeriod _filter = FilterPeriod.thisMonth;

  final List<Color> colorList = [
    Colors.deepOrange,
    Colors.blueAccent,
    Colors.green,
    Colors.purple,
    Colors.teal,
  ];

  // ── Date range helpers ──────────────────────────────────────────────────────

  DateTime get _startDate {
    final now = DateTime.now();
    if (_filter == FilterPeriod.thisMonth) {
      return DateTime(now.year, now.month, 1);
    }
    return DateTime(now.year, 1, 1); // Jan 1 of current year
  }

  DateTime get _endDate {
    final now = DateTime.now();
    if (_filter == FilterPeriod.thisMonth) {
      return DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    }
    return DateTime(now.year, 12, 31, 23, 59, 59); // Dec 31 of current year
  }

  String get _dateRangeLabel {
    final now = DateTime.now();
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    if (_filter == FilterPeriod.thisMonth) {
      final lastDay = DateTime(now.year, now.month + 1, 0).day;
      return '1 ${months[now.month - 1]} ${now.year} – '
          '$lastDay ${months[now.month - 1]} ${now.year}';
    }
    return '1 Jan ${now.year} – 31 Dec ${now.year}';
  }

  // ── Firestore streams (rebuild when _filter changes) ──────────────────────

  Stream<QuerySnapshot> get _expenseStream => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('expenses')
      .where('date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(_startDate))
      .where('date', isLessThanOrEqualTo: Timestamp.fromDate(_endDate))
      .snapshots();

  Stream<QuerySnapshot> get _incomeStream => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('income')
      .where('date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(_startDate))
      .where('date', isLessThanOrEqualTo: Timestamp.fromDate(_endDate))
      .snapshots();

  // Recent expenses — always last 5, no date filter
  Stream<QuerySnapshot> get _recentStream => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('expenses')
      .orderBy('createdAt', descending: true)
      .limit(5)
      .snapshots();

  // ── UI helpers ─────────────────────────────────────────────────────────────

  Widget _filterButton(String label, FilterPeriod period) {
    final active = _filter == period;
    return GestureDetector(
      onTap: () => setState(() => _filter = period),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        width: 160,
        decoration: BoxDecoration(
          color: active ? Colors.redAccent : Colors.transparent,
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Center(
          child: Text(
            label,
            style: headinglineText.copyWith(
              fontSize: 15,
              color: active ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpense()),
        ),
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Expense',
            style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ─────────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome Back', style: subHeadingText),
                        Text(
                          FirebaseAuth.instance.currentUser?.email ?? 'User',
                          style: headinglineText.copyWith(fontSize: 17),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // ✅ Profile avatar — initials from Firestore, no static asset
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const Profile()),
                    ),
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(uid)
                          .snapshots(),
                      builder: (context, snap) {
                        String initial = 'U';
                        if (snap.hasData && snap.data!.exists) {
                          final d =
                              snap.data!.data() as Map<String, dynamic>;
                          final name = d['name'] ?? '';
                          if (name.isNotEmpty)
                            initial = name[0].toUpperCase();
                        }
                        return CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.redAccent,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              Text('Manage Your\nExpenses', style: headinglineText),
              const SizedBox(height: 16),

              // ── Pie Chart Card ─────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(14),
                ),
                // ✅ FIXED: StreamBuilder — pie chart updates in real time
                child: StreamBuilder<QuerySnapshot>(
                  stream: _expenseStream,
                  builder: (context, snapshot) {
                    // ✅ FIXED: proper loading & error states
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SizedBox(
                        height: 260,
                        child:
                            Center(child: CircularProgressIndicator()),
                      );
                    }

                    // ✅ FIXED: user-friendly error message
                    if (snapshot.hasError) {
                      return SizedBox(
                        height: 260,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline,
                                  color: Colors.redAccent, size: 40),
                              const SizedBox(height: 8),
                              Text(
                                'Could not load expenses.\nCheck your connection.',
                                textAlign: TextAlign.center,
                                style:
                                    subHeadingText.copyWith(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Build totals & category map from live data
                    double total = 0;
                    final Map<String, double> categoryMap = {};

                    if (snapshot.hasData) {
                      for (var doc in snapshot.data!.docs) {
                        final data =
                            doc.data() as Map<String, dynamic>;
                        final amount =
                            double.tryParse(data['amount'].toString()) ??
                                0;
                        final category =
                            data['category'] as String? ?? 'Others';
                        total += amount;
                        categoryMap[category] =
                            (categoryMap[category] ?? 0) + amount;
                      }
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Expenses', style: headinglineText),
                            Text(
                              '\$${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 22,
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(_dateRangeLabel, style: subHeadingText),
                        const SizedBox(height: 12),

                        // Empty state
                        if (categoryMap.isEmpty)
                          SizedBox(
                            height: 220,
                            child: Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.pie_chart_outline,
                                      size: 56,
                                      color: Colors.grey.shade400),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No expenses for this period',
                                    style: headinglineText.copyWith(
                                        color: Colors.grey,
                                        fontSize: 16),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Tap "Add Expense" to get started',
                                    style: subHeadingText,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          // ✅ FIXED: Real-time pie chart via StreamBuilder
                          PieChart(
                            dataMap: categoryMap,
                            chartType: ChartType.ring,
                            ringStrokeWidth: 28,
                            chartRadius:
                                MediaQuery.of(context).size.width / 2,
                            centerText: 'Expenses',
                            colorList: colorList,
                            legendOptions:
                                const LegendOptions(showLegends: true),
                            chartValuesOptions:
                                const ChartValuesOptions(
                              showChartValueBackground: false,
                              showChartValues: true,
                              showChartValuesInPercentage: true,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // ── Filter Buttons (This Month / This Year) ────────────────────
              // ✅ NEW: buttons are now fully wired — tap to switch all data
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _filterButton('This Month', FilterPeriod.thisMonth),
                  _filterButton('This Year', FilterPeriod.thisYear),
                ],
              ),

              const SizedBox(height: 20),

              // ── Income vs Expense summary cards ───────────────────────────
              StreamBuilder<QuerySnapshot>(
                stream: _incomeStream,
                builder: (context, incomeSnap) {
                  return StreamBuilder<QuerySnapshot>(
                    stream: _expenseStream,
                    builder: (context, expenseSnap) {
                      double totalIncome = 0;
                      double totalExpense = 0;

                      if (incomeSnap.hasData) {
                        for (var doc in incomeSnap.data!.docs) {
                          totalIncome += double.tryParse(
                                  doc['amount'].toString()) ??
                              0;
                        }
                      }
                      if (expenseSnap.hasData) {
                        for (var doc in expenseSnap.data!.docs) {
                          totalExpense += double.tryParse(
                                  doc['amount'].toString()) ??
                              0;
                        }
                      }

                      // ✅ FIXED: dynamic progress bar
                      final double expenseRatio = totalIncome > 0
                          ? (totalExpense / totalIncome).clamp(0.0, 1.0)
                          : 0.0;

                      // ✅ Show warning if spending exceeds income
                      final bool overBudget =
                          totalIncome > 0 &&
                              totalExpense > totalIncome;

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              _SummaryCard(
                                label: 'Income',
                                amount:
                                    '\$${totalIncome.toStringAsFixed(2)}',
                                amountColor: Colors.green,
                                progressValue:
                                    totalIncome > 0 ? 1.0 : 0.0,
                                progressColor: Colors.orange,
                              ),
                              _SummaryCard(
                                label: 'Expenses',
                                amount:
                                    '\$${totalExpense.toStringAsFixed(2)}',
                                amountColor: overBudget
                                    ? Colors.red
                                    : Colors.redAccent,
                                progressValue: expenseRatio,
                                progressColor: overBudget
                                    ? Colors.red
                                    : Colors.blueAccent,
                              ),
                            ],
                          ),

                          // ✅ NEW: over-budget warning banner
                          if (overBudget)
                            Container(
                              margin: const EdgeInsets.only(top: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                border: Border.all(
                                    color: Colors.red.shade200),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded,
                                      color: Colors.redAccent, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'You\'ve spent more than your income this period!',
                                      style: subHeadingText.copyWith(
                                          color: Colors.red.shade700,
                                          fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Recent Expenses (real-time, always last 5) ─────────────────
              Text('Recent Expenses',
                  style: headinglineText.copyWith(fontSize: 19)),
              const SizedBox(height: 10),

              StreamBuilder<QuerySnapshot>(
                stream: _recentStream,
                builder: (context, snapshot) {
                  // ✅ FIXED: loading state
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  // ✅ FIXED: error state with message
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Could not load recent expenses.',
                        style:
                            subHeadingText.copyWith(color: Colors.red),
                      ),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      alignment: Alignment.center,
                      child: Text('No expenses recorded yet',
                          style: subHeadingText),
                    );
                  }

                  return Column(
                    children: snapshot.data!.docs.map((doc) {
                      final data =
                          doc.data() as Map<String, dynamic>;
                      final amount =
                          double.tryParse(data['amount'].toString()) ??
                              0;
                      final category =
                          data['category'] as String? ?? 'Others';
                      final date =
                          (data['date'] as Timestamp).toDate();

                      // Category icon map
                      final iconMap = {
                        'Shopping': Icons.shopping_bag_outlined,
                        'Grocery': Icons.local_grocery_store_outlined,
                        'Food': Icons.restaurant_outlined,
                        'Transport': Icons.directions_car_outlined,
                        'Others': Icons.receipt_long_outlined,
                      };

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                Colors.redAccent.withOpacity(0.12),
                            child: Icon(
                              iconMap[category] ??
                                  Icons.receipt_long_outlined,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                          ),
                          title: Text(category,
                              style: headinglineText.copyWith(
                                  fontSize: 15)),
                          subtitle: Text(
                            '${date.day.toString().padLeft(2, '0')}-'
                            '${date.month.toString().padLeft(2, '0')}-'
                            '${date.year}',
                            style: subHeadingText.copyWith(fontSize: 12),
                          ),
                          trailing: Text(
                            '\$${amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Reusable summary card ──────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final String amount;
  final Color amountColor;
  final double progressValue;
  final Color progressColor;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.amountColor,
    required this.progressValue,
    required this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width - 40) / 2;
    return Container(
      margin: const EdgeInsets.only(top: 5),
      height: 110,
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: headinglineText.copyWith(fontSize: 16)),
          const SizedBox(height: 4),
          Text(amount,
              style: headinglineText.copyWith(
                  fontSize: 17, color: amountColor),
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            borderRadius: BorderRadius.circular(20),
            value: progressValue,
            backgroundColor: Colors.grey.shade300,
            color: progressColor,
            minHeight: 8,
          ),
        ],
      ),
    );
  }
}