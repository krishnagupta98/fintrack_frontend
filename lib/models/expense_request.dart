class ExpenseRequest {
  final String title;
  final double amount;
  final String type;
  final String category;

  ExpenseRequest({
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
    };
  }
}