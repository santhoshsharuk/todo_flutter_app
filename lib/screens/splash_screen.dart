// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart'; // Required for SchedulerBinding
import 'package:todo/screens/todo_list_screen.dart'; // Import the next screen

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // Animation controllers and properties
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState(); // Always call super.initState() first!
    print("SplashScreen initState: Starting initialization..."); // Debug print

    // Initialize the animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500), // Animation duration
      vsync: this, // The ticker provider, needed for animations
    );
    print("SplashScreen initState: _animationController initialized."); // Debug print

    // Define the fade animation (from 0.0 opacity to 1.0 opacity)
    // Using CurvedAnimation for a smoother effect
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn, // Smooth fading
    );
    print("SplashScreen initState: _fadeAnimation initialized."); // Debug print


    // Use addPostFrameCallback to ensure animations start after the first frame is built
    // This is a robust way to handle animations on startup.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      print("SplashScreen: Post-frame callback triggered."); // Debug print
      _animationController.forward(); // Start the animation

      // Navigate to the next screen after the animation completes + a small buffer
      // The delay should be slightly longer than the animation duration.
      Future.delayed(const Duration(milliseconds: 1700), () { // 1500ms animation + 200ms buffer
        print("SplashScreen: Delayed navigation callback."); // Debug print
        // Ensure the widget is still mounted before navigating to prevent errors
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (BuildContext context) => const TodoListScreen(), // Navigate to TodoListScreen
            ),
          );
        } else {
          print("SplashScreen: Widget not mounted, navigation skipped."); // Debug print
        }
      });
    });
  }

  @override
  void dispose() {
    // Dispose the animation controller when the widget is removed from the widget tree
    // This is crucial to prevent memory leaks.
    print("SplashScreen dispose: Disposing _animationController."); // Debug print
    _animationController.dispose();
    super.dispose(); // Always call super.dispose() last!
  }

  @override
  Widget build(BuildContext context) {
    // If _fadeAnimation is accessed here before initState is fully complete,
    // the error will occur. The prints help diagnose this.
    print("SplashScreen build: Entering build method."); // Debug print
    // The actual usage of _fadeAnimation is inside FadeTransition.
    // If this print appears, it means build is running.

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          // Gradient background mimicking the image
          gradient: LinearGradient(
            colors: [
              Color.fromRGBO(37, 130, 121, 1), // Darker Teal
              Color.fromRGBO(106, 180, 168, 1), // Lighter Teal/Green
            ],
            begin: Alignment.topLeft, // Gradient starts from top-left
            end: Alignment.bottomRight, // Gradient ends at bottom-right
          ),
        ),
        child: Stack(
          fit: StackFit.expand, // The stack fills the container
          children: [
            // Abstract shape 1 (Top Left - light blue/green)
            Positioned(
              top: -50, // Position from the top edge
              left: -50, // Position from the left edge
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(186, 225, 206, 1), // Soft Mint Green
                  borderRadius: BorderRadius.circular(100), // Makes it a circle
                ),
              ),
            ),
            // Abstract shape 2 (Top Right - dark grey)
            Positioned(
              top: 50,
              right: -70,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(44, 55, 63, 1), // Dark Grey/Charcoal
                  borderRadius: BorderRadius.circular(90), // Makes it a circle
                ),
              ),
            ),
            // Abstract shape 3 (Bottom Right - yellow/orange)
            Positioned(
              bottom: -80,
              right: -80,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(250, 210, 120, 1), // Soft Yellow/Orange
                  borderRadius: BorderRadius.circular(110), // Makes it a circle
                ),
              ),
            ),
            // Content (Text) with animation
            Center( // Center aligns its child in the middle of the available space
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, // Vertically centers the column's children
                children: [
                  // FadeTransition animates its child's opacity
                  FadeTransition(
                    opacity: _fadeAnimation, // <-- This line uses _fadeAnimation
                    child: const Text(
                      'TOIO', // Changed from 'TODO' to 'TOIO' as in the image
                      style: TextStyle(
                        fontSize: 80.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        // fontFamily: 'Pacifico', // Uncomment and add font to pubspec.yaml if you want to use a custom font
                      ),
                    ),
                  ),
                  const SizedBox(height: 16), // A small space between the title and tagline
                  FadeTransition(
                    opacity: _fadeAnimation, // <-- This line also uses _fadeAnimation
                    child: const Text(
                      'The simplest todo app ever',
                      style: TextStyle(
                        fontSize: 20.0,
                        color: Colors.white70, // Slightly transparent white
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}