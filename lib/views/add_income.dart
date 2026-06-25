import "package:expense_tracking_app/constants.dart";
import "package:flutter/material.dart";
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import "profile.dart";

class AddIncome extends StatefulWidget {
  const AddIncome({super.key});

  @override
  State<AddIncome> createState() => _AddIncomeState();
}

class _AddIncomeState extends State<AddIncome> {
  final amountController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  Future pickDate() async {
    final date = await showDatePicker(
      context: context,

      initialDate: selectedDate,

      firstDate: DateTime(2020),

      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(top: 10.0, left: 10),
          child: Container(
            height: 60,
            width: 50,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white),
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(100),
            ),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back, size: 30, color: Colors.white),
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Add Income",
          style: headinglineText
              .copyWith(fontSize: 30.0)
              .copyWith(fontWeight: FontWeight.bold, letterSpacing: 2.0),
        ),
      ),
      body: SafeArea(
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Center(
          child: Image.asset(
            "assets/addincome.jpg",
            height: 220,
          ),
        ),

        const SizedBox(height: 30),

        Text(
          "Enter Amount",
          style: headinglineText,
        ),

        const SizedBox(height: 15),

        TextField(
          controller: amountController,
          keyboardType: TextInputType.number,

          decoration: InputDecoration(
            hintText: "Enter Amount",

            filled: true,
            fillColor: Colors.grey.shade100,

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),

        const SizedBox(height: 30),

        Text(
          "Select Date",
          style: headinglineText,
        ),

        const SizedBox(height: 15),

        GestureDetector(
          onTap: pickDate,

          child: Container(
            padding: EdgeInsets.all(15),

            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),

            child: Row(
              children: [

                Icon(
                  Icons.calendar_month,
                  color: Colors.redAccent,
                ),

                SizedBox(width: 15),

                Text(
                  "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}",
                  style: headinglineText,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,

          child: ElevatedButton(

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              minimumSize: Size(double.infinity, 60),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),

            onPressed: () async {
               print("Submit Clicked");

              if (amountController.text.trim().isEmpty) {

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Enter Amount"),
                  ),
                );

                return;
              }

              try {

                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection("income")
                    .add({

                  "amount":
                      double.parse(
                          amountController.text.trim()),

                  "date":
                      Timestamp.fromDate(
                          selectedDate),

                });

                amountController.clear();

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  SnackBar(
                    content:
                        Text("Income Added"),
                  ),
                );

                Navigator.pop(context);

              } catch (e) {

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  SnackBar(
                    content:
                        Text(e.toString()),
                  ),
                );
              }
            },

            child: Text(
              "Submit",
              style: headinglineText.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ),

        const SizedBox(height: 30),
      ],
    ),
  ),
),
    );
  }
}
