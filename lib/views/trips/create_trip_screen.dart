import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/trip_controller.dart';
import '../../models/destination_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CreateTripScreen extends StatefulWidget {
  final DestinationModel? destination;

  const CreateTripScreen({
    super.key,
    this.destination,
  });

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController destinationController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController travellersController =
      TextEditingController(text: '2');
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final TripController tripController = Get.find<TripController>();

  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    if (widget.destination != null) {
      destinationController.text = widget.destination!.name;
    }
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
    DateTime initialDate = now;

    if (isStart && startDate != null) {
      initialDate = startDate!;
    } else if (!isStart && endDate != null) {
      initialDate = endDate!;
    } else if (!isStart && startDate != null) {
      initialDate = startDate!;
    }

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        startDate = picked;
        startDateController.text = DateHelper.formatDate(picked);
        if (endDate != null && endDate!.isBefore(picked)) {
          endDate = picked;
          endDateController.text = DateHelper.formatDate(picked);
        }
      } else {
        endDate = picked;
        endDateController.text = DateHelper.formatDate(picked);
      }
    });
  }

  Future<void> saveTrip() async {
    if (!formKey.currentState!.validate()) return;

    if (startDate == null || endDate == null) {
      AppSnackbar.showError('Please choose both start and end dates.');
      return;
    }

    if (endDate!.isBefore(startDate!)) {
      AppSnackbar.showError('End date must be after start date.');
      return;
    }

    int travellersCount = int.tryParse(travellersController.text.trim()) ?? 2;
    if (travellersCount < 1) {
      travellersCount = 1;
    }

    bool created = await tripController.createTrip(
      destination: destinationController.text,
      startDate: startDate!,
      endDate: endDate!,
      travellers: travellersCount,
      budget: budgetController.text,
      notes: notesController.text,
    );

    if (!mounted) return;
    if (created) {
      tripController.navigateToMyTrips(
        successMessage: 'Your new trip has been added.',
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
        title: const Text('Create a trip'),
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
                    text: 'Create trip',
                    isLoading: tripController.isSaving.value,
                    onPressed: saveTrip,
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
