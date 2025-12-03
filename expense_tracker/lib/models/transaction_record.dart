import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionRecord {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final String debitAccountId; // "To"
  final String creditAccountId; // "From"

  TransactionRecord({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.debitAccountId,
    required this.creditAccountId,
  });

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'debitAccountId': debitAccountId,
      'creditAccountId': creditAccountId,
    };
  }

  factory TransactionRecord.fromMap(String id, Map<String, dynamic> map) {
    return TransactionRecord(
      id: id,
      description: map['description'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      debitAccountId: map['debitAccountId'] ?? '',
      creditAccountId: map['creditAccountId'] ?? '',
    );
  }
}
