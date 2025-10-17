import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/Appointment.dart';
import 'BarberHomeController.dart';
import 'authController.dart';

class AppointmentController extends GetxController {
  final RxList<Service> selectedServices = <Service>[].obs;
  final RxBool isLoading = false.obs;
  final String baseUrl = 'http://127.0.0.1:3000'; // Replace with your API URL

  void addService(Service service) {
    if (!selectedServices.any((s) => s.id == service.id)) {
      selectedServices.add(service);
    }
  }

  void removeService(Service service) {
    selectedServices.removeWhere((s) => s.id == service.id);
  }

  void clearSelection() {
    selectedServices.clear();
  }

  double get totalPrice {
    return selectedServices.fold(0, (sum, service) => sum + service.price);
  }

  int get totalDuration {
    return selectedServices.fold(0, (sum, service) => sum + service.duration);
  }

  Future<List<String>> getAvailableTimeSlots(String adminId, DateTime date) async {
    try {
      isLoading(true);

      final response = await http.get(
        Uri.parse('$baseUrl/appointments/availability/admin/$adminId?date=${date.toIso8601String()}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['availableSlots'] ?? []);
      }

      return [];
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch available time slots');
      return [];
    } finally {
      isLoading(false);
    }
  }

  Future<bool> bookAppointment({
    required String adminId,
    required DateTime date,
    required String time,
    required String notes,
  }) async {
    try {
      isLoading(true);

      final authController = Get.find<AuthController>();
      final token = authController.authToken.value;

      if (token.isEmpty) {
        Get.snackbar('Error', 'Please login to book an appointment');
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/appointments'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'adminId': adminId,
          'date': date.toIso8601String(),
          'startTime': time,
          'services': selectedServices.map((service) => {
            'serviceId': service.id,
          }).toList(),
          'notes': notes,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        Get.snackbar('Success', data['message'] ?? 'Appointment booked successfully');
        clearSelection();
        return true;
      } else {
        final data = json.decode(response.body);
        Get.snackbar('Error', data['message'] ?? 'Failed to book appointment');
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred while booking appointment: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<List<Appointment>> getUserAppointments() async {
    try {
      isLoading(true);

      final authController = Get.find<AuthController>();
      final token = authController.authToken.value;
      final userId = authController.userId.value;

      if (token.isEmpty) {
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/appointments/user/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['appointments'] as List)
            .map((appointment) => Appointment.fromJson(appointment))
            .toList();
      }

      return [];
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch appointments');
      return [];
    } finally {
      isLoading(false);
    }
  }
}