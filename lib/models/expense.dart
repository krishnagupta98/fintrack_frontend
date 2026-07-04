class Expense {
  final int? id;
  final String title;
  final double amount;
  final String type;
  final String category;
  final DateTime? dateTime;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.dateTime,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      if (dateTime != null) 'dateTime': dateTime!.toIso8601String(),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] is int ? json['id'] : (json['id'] as num?)?.toInt(),
      title: json['title'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      dateTime: json['dateTime'] != null ? DateTime.parse(json['dateTime']) : null,
    );
  }
}