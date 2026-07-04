import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/auth_provider.dart';
import '../../provider/expense_provider.dart';
import '../expenses/expense_form_screen.dart';
import '../expenses/expense_detail_screen.dart';
import '../notifications/notification_feed_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  late TabController _tabController;

  final List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  final Map<String, IconData> _categoryIcons = {
    'FOOD': Icons.restaurant_rounded,
    'TRANSPORT': Icons.directions_car_rounded,
    'SHOPPING': Icons.shopping_bag_rounded,
    'BILLS': Icons.receipt_long_rounded,
    'OTHER': Icons.more_horiz_rounded,
  };

  final Map<String, Color> _categoryColors = {
    'FOOD': const Color(0xFFEF4444),
    'TRANSPORT': const Color(0xFF3B82F6),
    'SHOPPING': const Color(0xFFF59E0B),
    'BILLS': const Color(0xFF10B981),
    'OTHER': const Color(0xFF8B5CF6),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseProvider>().fetchExpenses();
      context.read<ExpenseProvider>().fetchSummary();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<dynamic> get _filteredExpenses {
    final all = context.read<ExpenseProvider>().expenses;
    final typeFilter = ['ALL', 'INCOME', 'EXPENSE'][_tabController.index];
    return all.where((e) {
      final type = (e is Map ? e['type'] : e.type)?.toString().toUpperCase() ?? '';
      final dateStr = e is Map ? e['dateTime'] : e.dateTime?.toIso8601String();
      bool typeMatch = typeFilter == 'ALL' || type == typeFilter;
      bool monthMatch = true;
      if (dateStr != null) {
        final date = DateTime.tryParse(dateStr.toString());
        if (date != null) {
          monthMatch = date.month == _selectedMonth && date.year == _selectedYear;
        }
      }
      return typeMatch && monthMatch;
    }).toList()
      ..sort((a, b) {
        final da = DateTime.tryParse(((a is Map ? a['dateTime'] : a.dateTime?.toIso8601String()) ?? '').toString());
        final db = DateTime.tryParse(((b is Map ? b['dateTime'] : b.dateTime?.toIso8601String()) ?? '').toString());
        if (da == null || db == null) return 0;
        return db.compareTo(da);
      });
  }

  double get _filteredIncome => _filteredExpenses
      .where((e) => (e is Map ? e['type'] : e.type)?.toString().toUpperCase() == 'INCOME')
      .fold(0.0, (s, e) => s + ((e is Map ? e['amount'] : e.amount) as num? ?? 0).toDouble());

  double get _filteredExpense => _filteredExpenses
      .where((e) => (e is Map ? e['type'] : e.type)?.toString().toUpperCase() == 'EXPENSE')
      .fold(0.0, (s, e) => s + ((e is Map ? e['amount'] : e.amount) as num? ?? 0).toDouble());

  // Groups expenses by date label (Today / Yesterday / DD Mon)
  Map<String, List<dynamic>> get _groupedExpenses {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final Map<String, List<dynamic>> groups = {};

    for (final e in _filteredExpenses) {
      final dateStr = e is Map ? e['dateTime'] : e.dateTime?.toIso8601String();
      DateTime? date = dateStr != null ? DateTime.tryParse(dateStr.toString()) : null;
      String label;
      if (date == null) {
        label = 'Unknown';
      } else {
        final d = DateTime(date.year, date.month, date.day);
        if (d == today) {
          label = 'Today';
        } else if (d == yesterday) {
          label = 'Yesterday';
        } else {
          label = '${date.day} ${_months[date.month - 1]}';
        }
      }
      groups.putIfAbsent(label, () => []).add(e);
    }
    return groups;
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final h = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final m = date.minute.toString().padLeft(2, '0');
    final ampm = date.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final auth = context.watch<AuthProvider>();
    final grouped = _groupedExpenses;

    return Scaffold(
      backgroundColor: Colors.white,
      body: expenseProvider.isLoading && expenseProvider.expenses.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A73E8)))
          : RefreshIndicator(
              color: const Color(0xFF1A73E8),
              onRefresh: () async {
                await expenseProvider.fetchExpenses();
                await expenseProvider.fetchSummary();
              },
              child: CustomScrollView(
                slivers: [
                  // ── Header ──
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)],
                        ),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Hi, ${auth.username ?? 'User'} 👋',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.notifications_outlined,
                                            color: Colors.white, size: 22),
                                        onPressed: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                              builder: (_) => const NotificationFeedScreen()),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.logout_rounded,
                                            color: Colors.white, size: 22),
                                        onPressed: () async {
                                          await context.read<AuthProvider>().logout();
                                          Navigator.pushReplacementNamed(context, '/login');
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Compact stat bar
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    _StatItem(
                                      label: 'Income',
                                      amount: _filteredIncome,
                                      color: const Color(0xFF4CAF50),
                                    ),
                                    _Divider(),
                                    _StatItem(
                                      label: 'Spent',
                                      amount: _filteredExpense,
                                      color: const Color(0xFFFF5252),
                                    ),
                                    _Divider(),
                                    _StatItem(
                                      label: 'Net',
                                      amount: _filteredIncome - _filteredExpense,
                                      color: const Color(0xFFFFD740),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Month Pills ──
                  SliverToBoxAdapter(
                    child: Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 32,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _months.length,
                              itemBuilder: (_, i) {
                                final isSelected = i + 1 == _selectedMonth;
                                return GestureDetector(
                                  onTap: () => setState(() => _selectedMonth = i + 1),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF1A73E8)
                                          : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      _months[i],
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.grey.shade600,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Tab bar: All | Income | Expense
                          TabBar(
                            controller: _tabController,
                            labelColor: const Color(0xFF1A73E8),
                            unselectedLabelColor: Colors.grey.shade500,
                            labelStyle: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                            unselectedLabelStyle: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 13),
                            indicatorColor: const Color(0xFF1A73E8),
                            indicatorWeight: 2,
                            tabs: const [
                              Tab(text: 'All'),
                              Tab(text: 'Income'),
                              Tab(text: 'Expense'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Transaction List grouped by date ──
                  grouped.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long_outlined,
                                    size: 52, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  'No transactions for ${_months[_selectedMonth - 1]}',
                                  style: TextStyle(
                                      color: Colors.grey.shade400, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final keys = grouped.keys.toList();
                              final key = keys[index];
                              final items = grouped[key]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Date header
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                                    child: Text(
                                      key,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade500,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    color: Colors.white,
                                    child: Column(
                                      children: List.generate(items.length, (i) {
                                        final e = items[i];
                                        final title = (e is Map ? e['title'] : e.title)?.toString() ?? '';
                                        final amount = (e is Map ? e['amount'] : e.amount);
                                        final type = (e is Map ? e['type'] : e.type)?.toString().toUpperCase() ?? '';
                                        final category = (e is Map ? e['category'] : e.category)?.toString().toUpperCase() ?? 'OTHER';
                                        final dateStr = e is Map ? e['dateTime'] : e.dateTime?.toIso8601String();
                                        final isIncome = type == 'INCOME';
                                        final color = _categoryColors[category] ?? const Color(0xFF8B5CF6);
                                        final icon = _categoryIcons[category] ?? Icons.circle;
                                        final timeStr = _formatTime(dateStr?.toString());
                                        final catLabel = category.isNotEmpty
                                            ? category[0] + category.substring(1).toLowerCase()
                                            : '';

                                        return Column(
                                          children: [
                                            InkWell(
                                              onTap: () => Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) => ExpenseDetailScreen(expense: e),
                                                ),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 16, vertical: 12),
                                                child: Row(
                                                  children: [
                                                    // Circle icon
                                                    CircleAvatar(
                                                      radius: 22,
                                                      backgroundColor: color.withOpacity(0.12),
                                                      child: Icon(icon, color: color, size: 20),
                                                    ),
                                                    const SizedBox(width: 14),
                                                    // Title + category
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            title,
                                                            style: const TextStyle(
                                                              fontWeight: FontWeight.w600,
                                                              fontSize: 14,
                                                              color: Color(0xFF1A1A1A),
                                                            ),
                                                          ),
                                                          const SizedBox(height: 2),
                                                          Text(
                                                            catLabel,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: Colors.grey.shade500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    // Amount + time
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.end,
                                                      children: [
                                                        Text(
                                                          '${isIncome ? '+' : '-'}₹${(amount as num?)?.toStringAsFixed(0) ?? '0'}',
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.w700,
                                                            fontSize: 15,
                                                            color: isIncome
                                                                ? const Color(0xFF1E8E3E)
                                                                : const Color(0xFFD93025),
                                                          ),
                                                        ),
                                                        if (timeStr.isNotEmpty)
                                                          Text(
                                                            timeStr,
                                                            style: TextStyle(
                                                              fontSize: 11,
                                                              color: Colors.grey.shade400,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            if (i < items.length - 1)
                                              Divider(
                                                height: 1,
                                                indent: 68,
                                                color: Colors.grey.shade100,
                                              ),
                                          ],
                                        );
                                      }),
                                    ),
                                  ),
                                ],
                              );
                            },
                            childCount: grouped.keys.length,
                          ),
                        ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A73E8),
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
          );
          context.read<ExpenseProvider>().fetchExpenses();
          context.read<ExpenseProvider>().fetchSummary();
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  const _StatItem({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(
            '₹${amount.toStringAsFixed(0)}',
            style: const TextStyle(
                color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: Colors.white24);
  }
}