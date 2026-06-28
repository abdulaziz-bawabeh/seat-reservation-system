class PaymentModel {
  final int? id;
  final int? bookingId;
  final int amount;
  final String paymentMethod;
  final DateTime? paidAt;

  const PaymentModel({
    this.id,
    this.bookingId,
    required this.amount,
    required this.paymentMethod,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      bookingId: json['booking_id'] is int
          ? json['booking_id'] as int
          : int.tryParse('${json['booking_id']}'),
      amount: json['amount'] is int
          ? json['amount'] as int
          : int.tryParse('${json['amount']}') ?? 0,
      paymentMethod: (json['payment_method'] ?? '').toString(),
      paidAt: DateTime.tryParse('${json['paid_at']}'),
    );
  }
}
