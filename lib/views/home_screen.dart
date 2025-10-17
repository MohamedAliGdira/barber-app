import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../controllers/BarberHomeController.dart';

class BarberHomePage extends StatelessWidget {
  BarberHomePage({super.key});

  final BarberHomeController controller = Get.put(BarberHomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barber Shop'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {},
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gallery Slider
              _buildGallerySlider(),

              const SizedBox(height: 20),

              // Service Categories
              _buildServiceCategories(),

              const SizedBox(height: 20),

              // Services List
              _buildServicesList(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildGallerySlider() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: controller.slides.length,
        itemBuilder: (context, index) {
          final slide = controller.slides[index];
          return GestureDetector(
            onTap: () {
              // Navigate to gallery page
              Get.toNamed('/gallery', arguments: {
                'slides': controller.slides,
                'initialIndex': index
              });
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: CachedNetworkImageProvider(slide.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceCategories() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categories',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.categories.length,
              itemBuilder: (context, index) {
                final category = controller.categories[index];
                return GestureDetector(
                  onTap: () {
                    // Navigate to category services page
                    Get.toNamed('/category-services', arguments: {
                      'category': category,
                      'services': controller.getServicesByCategory(category.id)
                    });
                  },
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            image: DecorationImage(
                              image: CachedNetworkImageProvider(category.imageUrl),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          category.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular Services',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.services.take(5).length, // Show only 5 services
            itemBuilder: (context, index) {
              final service = controller.services[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: service.imageUrl.isNotEmpty
                      ? Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: CachedNetworkImageProvider(service.imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                      : const Icon(Icons.cut),
                  title: Text(service.name),
                  subtitle: Text('\$${service.price} • ${service.duration} min'),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark_border),
                    onPressed: () {},
                  ),
                  onTap: () {
                    // Navigate to service details
                    Get.toNamed('/service-details', arguments: {'service': service});
                  },
                ),
              );
            },
          ),
          if (controller.services.length > 5)
            TextButton(
              onPressed: () {
                Get.toNamed('/all-services', arguments: {'services': controller.services});
              },
              child: const Text('View All Services'),
            ),
        ],
      ),
    );
  }
}