class ExpenseSummaryDTO {
  final double totalAmount;
  final Map<String, double> categoryBreakdown;

  ExpenseSummaryDTO({
    required this.totalAmount,
    required this.categoryBreakdown,
  });

  factory ExpenseSummaryDTO.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['categoryBreakdown'] as Map<String, dynamic>? ?? {};
    final Map<String, double> targetBreakdown = {};
    
    rawBreakdown.forEach((key, value) {
      targetBreakdown[key] = (value as num).toDouble();
    });

    return ExpenseSummaryDTO(
    totalAmount: (json['totalamount'] as num?)?.toDouble() ?? 0.0,
      categoryBreakdown: targetBreakdown,
    );
  }
}