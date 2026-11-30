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
  final _formKey = GlobalKey<FormState>();
  final TripController _tripController = Get.find<TripController>();

  late final TextEditingController _destinationController;
  late final TextEditingController _startDateController;
  late final TextEditingController _endDateController;
  late final TextEditingController _travellersController;
  late final TextEditingController _budgetController;
  late final TextEditingController _notesController;

  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _startDate = trip.startDate;
    _endDate = trip.endDate;

    _destinationController = TextEditingController(text: trip.destination);
    _startDateController = TextEditingController(
      text: DateHelper.formatDate(_startDate),
    );
    _endDateController = TextEditingController(
      text: DateHelper.formatDate(_endDate),
    );
    _travellersController = TextEditingController(
      text: trip.travellers.toString(),
    );
    _budgetController = TextEditingController(text: trip.budget);
    _notesController = TextEditingController(text: trip.notes);
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _travellersController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = DateHelper.formatDate(picked);
        if (_endDate.isBefore(picked)) {
          _endDate = picked;
          _endDateController.text = DateHelper.formatDate(picked);
        }
      } else {
        _endDate = picked;
        _endDateController.text = DateHelper.formatDate(picked);
      }
    });
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      AppSnackbar.showError('End date must be after start date.');
      return;
    }

    final travellersCount =
        int.tryParse(_travellersController.text.trim()) ?? 1;

    final updated = await _tripController.updateTrip(
      existingTrip: widget.trip,
      destination: _destinationController.text,
      startDate: _startDate,
      endDate: _endDate,
      travellers: travellersCount < 1 ? 1 : travellersCount,
      budget: _budgetController.text,
      notes: _notesController.text,
    );

    if (!mounted) return;
    if (updated) {
      Get.back();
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
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  label: 'Destination',
                  hint: 'e.g. Bali, Indonesia',
                  controller: _destinationController,
                  validator: (value) =>
                      Validators.validateRequired(value, 'a destination'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Start date',
                  hint: 'Choose date',
                  controller: _startDateController,
                  readOnly: true,
                  onTap: () => _pickDate(isStart: true),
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
                  controller: _endDateController,
                  readOnly: true,
                  onTap: () => _pickDate(isStart: false),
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
                  controller: _travellersController,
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
                  controller: _budgetController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Notes',
                  hint: 'Add a few trip details',
                  controller: _notesController,
                  maxLines: 3,
                ),
                const SizedBox(height: 26),
                Obx(
                  () => CustomButton(
                    text: 'Save changes',
                    isLoading: _tripController.isSaving.value,
                    onPressed: _saveChanges,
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
