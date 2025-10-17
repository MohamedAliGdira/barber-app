import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BarberHomeController extends GetxController {
  var isLoading = true.obs;
  var categories = <Category>[].obs;
  var services = <Service>[].obs;
  var slides = <Slide>[].obs;
  var selectedCategoryId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllData();
  }

  Future<void> fetchAllData() async {
    try {
      isLoading(true);

      await Future.wait([fetchCategories(), fetchServices(), fetchSlides()]);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load data: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchCategories() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:3000/categories'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        categories.assignAll(
          (data['categories'] as List)
              .map((category) => Category.fromJson(category))
              .toList(),
        );
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<void> fetchServices() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:3000/services'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        services.assignAll(
          (data['services'] as List)
              .map((service) => Service.fromJson(service))
              .toList(),
        );
      } else {
        throw Exception('Failed to load services');
      }
    } catch (e) {
      throw Exception('Failed to load services: $e');
    }
  }

  Future<void> fetchSlides() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:3000/slides'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        slides.assignAll(
          (data['slides'] as List)
              .map((slide) => Slide.fromJson(slide))
              .toList(),
        );
      } else {
        throw Exception('Failed to load slides');
      }
    } catch (e) {
      throw Exception('Failed to load slides: $e');
    }
  }

  List<Service> getServicesByCategory(String categoryId) {
    // In a real app, you would filter services by category ID
    // For now, we'll return all services
    return services.toList();
  }
}

// Model classes
class Category {
  final String id;
  final String label;
  final String imageUrl;

  Category({required this.id, required this.label, required this.imageUrl});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'],
      label: json['label'],
      imageUrl: json['imageUrl'],
    );
  }
}

class Service {
  final String id;
  final String name;
  final String description;
  final double price;
  final int duration;
  final String imageUrl;
  final String adminId;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.imageUrl,
    required this.adminId,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['_id'],
      name: json['name'],
      description: json['description'] ?? '',
      price:
          (json['price'] is int)
              ? (json['price'] as int).toDouble()
              : json['price'],
      duration: json['duration'],
      imageUrl: json['imageUrl'] ?? '',
      adminId: json['admin'],
    );
  }
}

class Slide {
  final String id;
  final String imageUrl;

  Slide({required this.id, required this.imageUrl});

  factory Slide.fromJson(Map<String, dynamic> json) {
    return Slide(id: json['_id'], imageUrl: json['imageUrl']);
  }
}
