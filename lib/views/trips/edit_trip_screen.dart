import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/trip_controller.dart';
import '../../models/trip_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EditTripScreen extends StatefulWidget {
  final TripModel trip;

  const EditTripScreen({
    super.key,
    required this.trip,
  });

  @override
  State<EditTripScreen> createState() => _EditTripScreenState();
}

class _EditTripScreenState extends State<EditTripScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TripController tripController = Get.find<TripController>();

  late TextEditingController destinationController;
  late TextEditingController startDateController;
  late TextEditingController endDateController;
  late TextEditingController travellersController;
  late TextEditingController budgetController;
  late TextEditingController notesController;

  late DateTime startDate;
  late DateTime endDate;

  @override
  void initState() {
    super.initState();
    TripModel trip = widget.trip;
    startDate = trip.startDate;
    endDate = trip.endDate;

    destinationController = TextEditingController(text: trip.destination);
    startDateController = TextEditingController(
      text: DateHelper.formatDate(startDate),
    );
    endDateController = TextEditingController(
      text: DateHelper.formatDate(endDate),
    );
    travellersController = TextEditingController(
      text: trip.travellers.toString(),
    );
    budgetController = TextEditingController(text: trip.budget);
    notesController = TextEditingController(text: trip.notes);
  }

  @override
  void dispose() {
    destinationController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    travellersController.dispose();
    budgetController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate({required bool isStart}) async {
    DateTime now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        startDate = picked;
        startDateController.text = DateHelper.formatDate(picked);
        if (endDate.isBefore(picked)) {
          endDate = picked;
          endDateController.text = DateHelper.formatDate(picked);
        }
      } else {
        endDate = picked;
        endDateController.text = DateHelper.formatDate(picked);
      }
    });
  }

  Future<void> saveChanges() async {
    if (!formKey.currentState!.validate()) return;

    if (endDate.isBefore(startDate)) {
      AppSnackbar.showError('End date must be after start date.');
      return;
    }

    int travellersCount = int.tryParse(travellersController.text.trim()) ?? 1;
    if (travellersCount < 1) {
      travellersCount = 1;
    }

    bool updated = await tripController.updateTrip(
      existingTrip: widget.trip,
      destination: destinationController.text,
      startDate: startDate,
      endDate: endDate,
      travellers: travellersCount,
      budget: budgetController.text,
      notes: notesController.text,
    );

    if (!mounted) return;
    if (updated) {
      tripController.navigateToMyTrips(
        successMessage: 'Trip details updated.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
        ),
        title: const Text('Edit trip'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                CustomTextField(
                  label: 'Destination',
                  hint: 'e.g. Bali, Indonesia',
                  controller: destinationController,
                  validator: (value) =>
                      Validators.validateRequired(value, 'a destination'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Start date',
                  hint: 'Choose date',
                  controller: startDateController,
                  readOnly: true,
                  onTap: () => pickDate(isStart: true),
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'End date',
                  hint: 'Choose date',
                  controller: endDateController,
                  readOnly: true,
                  onTap: () => pickDate(isStart: false),
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Travellers',
                  hint: '2 people',
                  controller: travellersController,
                  keyboardType: TextInputType.number,
                  validator: (value) => Validators.validateRequired(
                    value,
                    'number of travellers',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Budget',
                  hint: 'Enter your budget',
                  controller: budgetController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Notes',
                  hint: 'Add a few trip details',
                  controller: notesController,
                  maxLines: 3,
                ),
                const SizedBox(height: 26),
                Obx(
                  () => CustomButton(
                    text: 'Save changes',
                    isLoading: tripController.isSaving.value,
                    onPressed: saveChanges,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
