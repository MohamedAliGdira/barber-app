import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/AppointmentController.dart';
import '../controllers/BarberHomeController.dart';

class BookAppointmentPage extends StatefulWidget {
  const BookAppointmentPage({super.key});

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  final AppointmentController appointmentController = Get.find<AppointmentController>();
  final BarberHomeController barberController = Get.find<BarberHomeController>();

  DateTime selectedDate = DateTime.now();
  String? selectedTime;
  final TextEditingController notesController = TextEditingController();
  final RxList<String> availableTimeSlots = <String>[].obs;
  final RxBool loadingTimeSlots = false.obs;

  @override
  void initState() {
    super.initState();
    _loadAvailableTimeSlots();
  }

  Future<void> _loadAvailableTimeSlots() async {
    loadingTimeSlots(true);
    // Assuming there's only one admin for now
    final adminId = 'your-admin-id'; // Replace with actual admin ID
    final slots = await appointmentController.getAvailableTimeSlots(adminId, selectedDate);
    availableTimeSlots.value = slots;
    loadingTimeSlots(false);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        selectedTime = null;
      });
      _loadAvailableTimeSlots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected services summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selected Services',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ...appointmentController.selectedServices.map((service) =>
                        ListTile(
                          leading: const Icon(Icons.cut),
                          title: Text(service.name),
                          trailing: Text('\$${service.price}'),
                          contentPadding: EdgeInsets.zero,
                        )
                    ).toList(),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          '\$${appointmentController.totalPrice}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                    Text('Duration: ${appointmentController.totalDuration} minutes'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Date selection
            const Text('Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(DateFormat('EEEE, MMMM d, y').format(selectedDate)),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () => _selectDate(context),
            ),

            const SizedBox(height: 20),

            // Time selection
            const Text('Select Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Obx(() => loadingTimeSlots.value
                ? const Center(child: CircularProgressIndicator())
                : availableTimeSlots.isEmpty
                ? const Text('No available time slots for this date')
                : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableTimeSlots.map((time) =>
                  ChoiceChip(
                    label: Text(time),
                    selected: selectedTime == time,
                    onSelected: (selected) {
                      setState(() {
                        selectedTime = selected ? time : null;
                      });
                    },
                  )
              ).toList(),
            ),
            ),

            const SizedBox(height: 20),

            // Notes
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 30),

            // Book button
            SizedBox(
              width: double.infinity,
              child: Obx(() => appointmentController.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: selectedTime == null ? null : () async {
                  final success = await appointmentController.bookAppointment(
                    adminId: 'your-admin-id', // Replace with actual admin ID
                    date: selectedDate,
                    time: selectedTime!,
                    notes: notesController.text,
                  );

                  if (success) {
                    Get.until((route) => route.settings.name == '/home');
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Confirm Appointment'),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}