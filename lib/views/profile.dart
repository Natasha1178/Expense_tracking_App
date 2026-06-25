import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracking_app/constants.dart';
import 'package:expense_tracking_app/views/add_expense.dart';
import 'package:expense_tracking_app/views/add_income.dart';
import 'package:expense_tracking_app/views/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(top: 10.0, left: 10),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Icon(Icons.arrow_back, size: 30, color: Colors.white),
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Profile",
          style: headinglineText.copyWith(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            

          ),
        ),
      ),

      // ✅ StreamBuilder loads name live from Firestore
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .snapshots(),
        builder: (context, snapshot) {
          String name = "User";
          String email =
              FirebaseAuth.instance.currentUser?.email ?? "";

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            name = data["name"] ?? "User";
          }

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile avatar with initials
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    height: 100,
                    width: 100,
                    child: Center(
                      child: Text(
                        name.isNotEmpty
                            ? name[0].toUpperCase()
                            : "U",
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ✅ Dynamic name from Firestore
                  Text(name,
                      style: headinglineText.copyWith(fontSize: 20)),
                  Text(email,
                      style: subHeadingText.copyWith(fontSize: 14)),

                  SizedBox(
                      height: MediaQuery.of(context).size.height * 0.04),

                  CardWidget(
                    title: "Name",
                    subtitle: name,
                    iconshow: Icons.people_alt,
                  ),
                  CardWidget(
                    title: "Email",
                    subtitle: email,
                    iconshow: Icons.email_outlined,
                  ),

                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddExpense()),
                    ),
                    child: CardWidget(
                      title: "Add Expenses",
                      subtitle: "Track a new expense",
                      iconshow: Icons.add_chart_sharp,
                    ),
                  ),

                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddIncome()),
                    ),
                    child: CardWidget(
                      title: "Add Income",
                      subtitle: "Record your income",
                      iconshow: Icons.attach_money,
                    ),
                  ),

                  GestureDetector(
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    child: CardWidget(
                      title: "Logout",
                      subtitle: "Sign out of your account",
                      iconshow: Icons.logout_rounded,
                    ),
                  ),

                  GestureDetector(
                    onTap: () async {
                      // Show confirmation dialog before deleting
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Delete Account"),
                          content: const Text(
                              "This will permanently delete your account and all data. Are you sure?"),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, true),
                              child: const Text("Delete",
                                  style:
                                      TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        try {
                          // Delete Firestore data first
                          await FirebaseFirestore.instance
                              .collection("users")
                              .doc(uid)
                              .delete();
                          await FirebaseAuth.instance.currentUser
                              ?.delete();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                            (route) => false,
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  "Please log out and log back in, then try again"),
                            ),
                          );
                        }
                      }
                    },
                    child: CardWidget(
                      title: "Delete Account",
                      subtitle: "Permanently remove your account",
                      iconshow: Icons.delete,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CardWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData iconshow;

  const CardWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconshow,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      color: Colors.redAccent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        title: Text(title,
            style: headinglineText.copyWith(color: Colors.white)),
        subtitle: subtitle.isNotEmpty
            ? Text(subtitle,
                style: subHeadingText.copyWith(color: Colors.white70))
            : null,
        leading: Icon(iconshow, color: Colors.white, size: 25),
        trailing:
            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
      ),
    );
  }
}