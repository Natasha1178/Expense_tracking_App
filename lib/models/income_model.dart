import 'package:cloud_firestore/cloud_firestore.dart';

class IncomeModel {
  String id;
  String userId;
  double amount;
  DateTime date;

  IncomeModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "amount": amount,
        "date": date,
      };

  factory IncomeModel.fromMap(Map<String, dynamic> map) => IncomeModel(
        id: map["id"],
        userId: map["userId"],
        amount: (map["amount"] as num).toDouble(),
        date: (map["date"] as Timestamp).toDate(),
      );
}