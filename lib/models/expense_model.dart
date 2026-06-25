import 'package:cloud_firestore/cloud_firestore.dart';
class ExpenseModel{
  String id;
  String userid;
  double amount;
  String category;
  DateTime date;

  ExpenseModel({
    required this.id,
    required this.userid,
    required this.amount,
    required this.category,
    required this.date,
  });
Map<String,dynamic>toMap()=>{
"id":id,
"userid": userid,
"amount":amount,
"category": category,
"date":date,

};
factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
        id: map["id"],
        userid: map["userid"],
        amount: (map["amount"] as num).toDouble(),
        category: map["category"],
        date: (map["date"] as Timestamp).toDate(),
      );
}