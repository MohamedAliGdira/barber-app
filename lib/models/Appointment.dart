// models/appointment.dart
import 'package:flutter/material.dart';

class Appointment {
  final String id;
  final String userId;
  final String adminId;
  final DateTime date;
  final String startTime;
  final int duration;
  final double totalPrice;
  final List<AppointmentService> services;
  final String status;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Appointment({
    required this.id,
    required this.userId,
    required this.adminId,
    required this.date,
    required this.startTime,
    required this.duration,
    required this.totalPrice,
    required this.services,
    this.status = 'pending',
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  // Factory method to create Appointment from JSON
  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['_id'] ?? json['id'],
      userId: json['user'] is String ? json['user'] : json['user']['_id'],
      adminId: json['admin'] is String ? json['admin'] : json['admin']['_id'],
      date: DateTime.parse(json['date']),
      startTime: json['startTime'],
      duration: json['duration'],
      totalPrice: (json['totalPrice'] is int)
          ? (json['totalPrice'] as int).toDouble()
          : json['totalPrice'],
      services: (json['services'] as List)
          .map((service) => AppointmentService.fromJson(service))
          .toList(),
      status: json['status'] ?? 'pending',
      notes: json['notes'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
    );
  }

  // Convert Appointment to JSON
  Map<String, dynamic> toJson() {
    return {
      'user': userId,
      'admin': adminId,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'duration': duration,
      'totalPrice': totalPrice,
      'services': services.map((service) => service.toJson()).toList(),
      'status': status,
      'notes': notes,
    };
  }

  // Get end time based on start time and duration
  String get endTime {
    final timeParts = startTime.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    final totalMinutes = hour * 60 + minute + duration;
    final endHour = (totalMinutes ~/ 60) % 24;
    final endMinute = totalMinutes % 60;

    return '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';
  }

  // Get formatted date string
  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Get formatted time range
  String get formattedTimeRange {
    return '$startTime - $endTime';
  }

  // Check if appointment is in the past
  bool get isPast {
    final now = DateTime.now();
    final appointmentDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(startTime.split(':')[0]),
      int.parse(startTime.split(':')[1]),
    );
    return appointmentDateTime.isBefore(now);
  }

  // Check if appointment is today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Get status color
  Color get statusColor {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status text
  String get statusText {
    switch (status) {
      case 'confirmed':
        return 'Confirmed';
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  // Check if appointment can be cancelled
  bool get canCancel {
    return status == 'pending' || status == 'confirmed';
  }

  // Check if appointment can be modified
  bool get canModify {
    return status == 'pending' && !isPast;
  }
}

// Appointment Service Model
class AppointmentService {
  final String serviceId;
  final String name;
  final double price;
  final int duration;

  AppointmentService({
    required this.serviceId,
    required this.name,
    required this.price,
    required this.duration,
  });

  factory AppointmentService.fromJson(Map<String, dynamic> json) {
    return AppointmentService(
      serviceId: json['serviceId'] ?? json['_id'],
      name: json['name'],
      price: (json['price'] is int) ? (json['price'] as int).toDouble() : json['price'],
      duration: json['duration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'name': name,
      'price': price,
      'duration': duration,
    };
  }
}