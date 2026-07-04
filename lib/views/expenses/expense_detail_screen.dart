import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/expense_provider.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final dynamic expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  static const Map<String, IconData> _categoryIcons = {
    'FOOD': Icons.restaurant_rounded,
    'TRANSPORT': Icons.directions_car_rounded,
    'SHOPPING': Icons.shopping_bag_rounded,
    'BILLS': Icons.receipt_long_rounded,
    'OTHER': Icons.more_horiz_rounded,
  };

  static const Map<String, Color> _categoryColors = {
    'FOOD': Color(0xFFEF4444),
    'TRANSPORT': Color(0xFF3B82F6),
    'SHOPPING': Color(0xFFF59E0B),
    'BILLS': Color(0xFF10B981),
    'OTHER': Color(0xFF8B5CF6),
  };

  @override
  Widget build(BuildContext context) {
    final title = (expense is Map ? expense['title'] : expense.title)?.toString() ?? '';
    final amount = (expense is Map ? expense['amount'] : expense.amount);
    final type = (expense is Map ? expense['type'] : expense.type)?.toString().toUpperCase() ?? '';
    final category = (expense is Map ? expense['category'] : expense.category)?.toString().toUpperCase() ?? '';
    final dateStr = expense is Map ? expense['dateTime'] : expense.dateTime?.toIso8601String();
    final id = (expense is Map ? expense['id'] : expense.id)?.toString() ?? '';
    final date = dateStr != null ? DateTime.tryParse(dateStr.toString()) : null;
    final isIncome = type == 'INCOME';
    final color = _categoryColors[category] ?? const Color(0xFF6366F1);
    final icon = _categoryIcons[category] ?? Icons.circle;

    final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF1E1B4B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Transaction Detail',
          style: TextStyle(
            color: Color(0xFF1E1B4B),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Amount Hero Card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color,
                    color.withOpacity(0.7),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${isIncome ? '+' : '-'}₹${(amount as num?)?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isIncome ? 'INCOME' : 'EXPENSE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Details Card ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.tag_rounded,
                    label: 'Transaction ID',
                    value: '#$id',
                    color: const Color(0xFF6366F1),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: icon,
                    label: 'Category',
                    value: category[0] + category.substring(1).toLowerCase(),
                    color: color,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.swap_vert_rounded,
                    label: 'Type',
                    value: isIncome ? 'Income' : 'Expense',
                    color: isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.calendar_today_rounded,
                    label: 'Date',
                    value: date != null
                        ? '${date.day} ${months[date.month - 1]} ${date.year}'
                        : 'N/A',
                    color: const Color(0xFF4F46E5),
                  ),
                  if (date != null) ...[
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.access_time_rounded,
                      label: 'Time',
                      value:
                          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                      color: const Color(0xFF4F46E5),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Delete Button ──
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete Transaction'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final id = expense is Map ? expense['id'] : expense.id;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Transaction?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () async {
              await context.read<ExpenseProvider>().deleteExpense(id);
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to dashboard
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF1E1B4B),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}