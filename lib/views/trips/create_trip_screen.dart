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
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _travellersController = TextEditingController(text: '2');
  final _budgetController = TextEditingController();
  final _notesController = TextEditingController();

  final TripController _tripController = Get.find<TripController>();

  DateTime? _startDate;
  DateTime? _endDate;
  String _themeStyle = 'ocean';

  @override
  void initState() {
    super.initState();
    final place = widget.destination;
    if (place != null) {
      _destinationController.text = place.name;
      _themeStyle = place.themeStyle;
    }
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
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now.add(const Duration(days: 3)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = DateHelper.formatDate(picked);
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked;
          _endDateController.text = DateHelper.formatDate(picked);
        }
      } else {
        _endDate = picked;
        _endDateController.text = DateHelper.formatDate(picked);
      }
    });
  }

  Future<void> _saveTrip() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _endDate == null) {
      AppSnackbar.showError('Please choose both start and end dates.');
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      AppSnackbar.showError('End date must be after start date.');
      return;
    }

    final travellersCount =
        int.tryParse(_travellersController.text.trim()) ?? 2;

    final created = await _tripController.createTrip(
      destination: _destinationController.text,
      startDate: _startDate!,
      endDate: _endDate!,
      travellers: travellersCount < 1 ? 1 : travellersCount,
      budget: _budgetController.text,
      notes: _notesController.text,
      themeStyle: _themeStyle,
    );

    if (!mounted) return;
    if (created) {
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
        title: const Text('Create a trip'),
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
                    text: 'Create trip',
                    isLoading: _tripController.isSaving.value,
                    onPressed: _saveTrip,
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
