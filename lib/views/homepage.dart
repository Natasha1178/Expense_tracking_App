import 'package:expense_tracking_app/constants.dart';
import 'package:expense_tracking_app/views/login_screen.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    // Safely get screen dimensions outside the builder
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color.fromARGB(129, 82, 215, 236),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Using SingleChildScrollView prevents layout crashes on tiny devices
            return SingleChildScrollView(
              child: ConstrainedBox(
                // Forces the content column to occupy at least the full height of the screen
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // --- TOP SECTION (Image & Dynamic Spacing) ---
                      // Replaced hardcoded heights with dynamic percentages of the screen height
                      SizedBox(height: screenSize.height * 0.05), 
                      
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(screenSize.width * 0.3), // Dynamic circle radius
                          child: Image.asset(
                            "assets/mainpic.jpg",
                            height: screenSize.height * 0.25, // Responsive height relative to screen
                            width: screenSize.height * 0.25,  // Kept square aspect ratio
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      
                      SizedBox(height: screenSize.height * 0.07),

                      // --- BOTTOM SECTION (White Card Info) ---
                      // Expanded ensures this card pushes to the bottom and fills remaining space
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 8.0),
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(40),
                              topRight: Radius.circular(40),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center, // Centers contents inside the card
                            children: [
                              Text(
                                "Manage Your\nDaily Life Expenses",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  // Font scale factor based on screen width to prevent text overflow
                                  fontSize: screenSize.width * 0.055, 
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  "Streamline, manage, and optimize your spending with an easy-to-use digital assistant that never forgets",
                                  textAlign: TextAlign.center,
                                  style: subHeadingText.copyWith(
                                    fontSize: screenSize.width * 0.04, // Responsive text size
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                              
                              // --- GET STARTED BUTTON ---
                              InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                                ),
                                child: Container(
                                  height: 55,
                                  width: double.infinity, // Automatically spans full available card width
                                  margin: const EdgeInsets.symmetric(horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(15.0),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "Get Started",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}