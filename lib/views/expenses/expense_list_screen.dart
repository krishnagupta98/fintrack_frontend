import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/expense_provider.dart';
import 'expense_form_screen.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('All Historical Ledger Entries')),
      body: provider.expenses.isEmpty
          ? const Center(child: Text('No explicit ledger entities recorded.'))
          : ListView.builder(
              itemCount: provider.expenses.length,
              itemBuilder: (context, index) {
                final item = provider.expenses[index];
                return Dismissible(
                  key: Key(item.id.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => provider.deleteExpense(item.id!),
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: Text('${item.category} • ${item.dateTime?.toLocal().toString().substring(0,16) ?? ""}'),
                    trailing: Text('₹${item.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExpenseFormScreen(targetExpense: item))),
                  ),
                );
              },
            ),
    );
  }
}