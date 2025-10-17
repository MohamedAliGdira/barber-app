import 'package:get/get.dart';

import 'package:barber/views/splash_screen.dart';

import 'package:barber/views/service_details_page.dart';
import '../views/onboarding_screen.dart';
import '../views/appointment_history_page.dart';
import '../views/book_appointment_page.dart';
import '../views/chat_page.dart';
import '../views/forgot_password_page.dart';
import '../views/home_screen.dart';
import '../views/login_page.dart';
import '../views/reset_password_page.dart';
import '../views/sign_up_page.dart';


abstract class AppPages {
  static final pages = [
    GetPage(
      name: '/splashScreen',
      page: () => SplashScreen(),
    ),
    GetPage(
      name: '/onboarding',
      page: () => OnboardingScreen(),
    ),
    // Authentication Routes
    GetPage(
      name: '/login',
      page: () => LoginPage(),
    ),
    GetPage(
      name: '/signup',
      page: () => SignupPage(),
    ),
    GetPage(
      name: '/forgot-password',
      page: () => ForgotPasswordPage(),
    ),
    GetPage(
      name: '/reset-password',
      page: () => ResetPasswordPage(token: Get.parameters['token'] ?? ''),
    ),

    // Main App Routes
    GetPage(
      name: '/home',
      page: () => BarberHomePage(),
    ),

    // Service Related Routes
    GetPage(
      name: '/service-details',
      page: () => ServiceDetailsPage(),
    ),
    // Appointment Routes
    GetPage(
      name: '/book-appointment',
      page: () => BookAppointmentPage(),
    ),
    GetPage(
      name: '/appointments-history',
      page: () => AppointmentsHistoryPage(),
    ),

    // Chat Route
    GetPage(
      name: '/chat',
      page: () => ChatPage(),
    ),


    // Add more routes as needed for your application
  ];
}