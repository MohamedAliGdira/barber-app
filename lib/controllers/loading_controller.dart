import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProgressController extends GetxController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;
  var progress = 0.0.obs;
  RxString dots = ".".obs;

  bool _isRunning = true;

  int _currentStep = 0;
  final int _totalSteps = 3;

  @override
  void onInit() {
    super.onInit();
    animateDots();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6), // Total time for the full animation
    );

    animationController.addListener(() {
      progress.value = animationController.value;
    });

    _runStep();
  }

  void animateDots() async {
    final dotStates = [".", "..", "..."];
    int i = 0;
    while (_isRunning) {
      await Future.delayed(Duration(milliseconds: 500));
      if (!_isRunning) break; // Exit cleanly when disposed
      dots.value = dotStates[i % dotStates.length];
      i++;
    }
  }

  void _runStep() async {
    if (_currentStep < _totalSteps) {
      double start = _currentStep / _totalSteps;
      double end = (_currentStep + 1) / _totalSteps;

      animationController.animateTo(end, duration: const Duration(seconds: 1));

      _currentStep++;
      await Future.delayed(const Duration(seconds: 2)); // pause 1 sec
      _runStep(); // run next step
    }
  }

  @override
  void onClose() {
    _isRunning = false; // Stops the loop
    animationController.dispose();
    dots.close();
    super.onClose();
  }
}
