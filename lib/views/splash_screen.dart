import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashController controller = Get.put(SplashController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Floating stars with independent animations
          ...List.generate(3, (index) {
            return AnimatedBuilder(
              animation: controller.floatAnimations[index],
              builder: (context, child) {
                return Positioned.fill(
                  child: Align(
                    alignment: Alignment(
                      controller.starPositions[index].dx,
                      controller.starPositions[index].dy +
                          controller.floatAnimations[index].value,
                    ),
                    child: Transform.rotate(
                      angle: controller.floatAnimations[index].value * 0.5,
                      child: Opacity(
                        opacity: 1,
                        child: Image.asset(
                          'assets/star${index + 1}.png',
                          width: 40 + index * 5, // Slightly different sizes
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.asset(
                  'assets/logo.png',
                  width: 150,
                  height: 150,
                ),

                const SizedBox(height: 20),

                // App name
                const Text(
                  'AI Image',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 150),

                // Loading indicator
                const CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}