import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/utils/app_snackbar.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/primary_button.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _seatsController = TextEditingController(text: '20');
  final _priceController = TextEditingController(text: '0');

  DateTime? _startAt;
  DateTime? _endAt;
  DateTime? _registrationDeadline;
  String _status = 'active';

  bool _isLoading = false;

  Future<DateTime?> _pickDateTime(DateTime? initial) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDate: initial ?? now,
    );

    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial ?? now),
    );

    if (time == null) return null;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startAt == null || _endAt == null || _registrationDeadline == null) {
      showAppSnackBar(context, 'اختر كل التواريخ المطلوبة.', isError: true);
      return;
    }

    final token = context.read<AuthProvider>().token!;
    setState(() => _isLoading = true);

    try {
      await _adminService.createEvent(
        token,
        body: {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'location': _locationController.text.trim(),
          'event_start_at': _startAt!.toIso8601String(),
          'event_end_at': _endAt!.toIso8601String(),
          'registration_deadline': _registrationDeadline!.toIso8601String(),
          'total_seats': int.parse(_seatsController.text.trim()),
          'price': int.parse(_priceController.text.trim()),
          'status': _status,
        },
      );

      if (!mounted) return;
      showAppSnackBar(context, 'تم إنشاء الحدث بنجاح.');

      _titleController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _seatsController.text = '20';
      _priceController.text = '0';
      setState(() {
        _startAt = null;
        _endAt = null;
        _registrationDeadline = null;
        _status = 'active';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'تعذر إنشاء الحدث.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _seatsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Widget _dateTile({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_month_rounded),
        ),
        child: Text(value == null ? 'اختر التاريخ والوقت' : AppDateUtils.full(value)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'إنشاء فعالية جديدة',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان الحدث',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'أدخل العنوان' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'الوصف',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'الموقع',
                  prefixIcon: Icon(Icons.location_on_rounded),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'أدخل الموقع' : null,
              ),
              const SizedBox(height: 14),
              _dateTile(
                label: 'بداية الحدث',
                value: _startAt,
                onTap: () async {
                  final value = await _pickDateTime(_startAt);
                  if (value != null) setState(() => _startAt = value);
                },
              ),
              const SizedBox(height: 14),
              _dateTile(
                label: 'نهاية الحدث',
                value: _endAt,
                onTap: () async {
                  final value = await _pickDateTime(_endAt);
                  if (value != null) setState(() => _endAt = value);
                },
              ),
              const SizedBox(height: 14),
              _dateTile(
                label: 'آخر موعد للتسجيل',
                value: _registrationDeadline,
                onTap: () async {
                  final value = await _pickDateTime(_registrationDeadline);
                  if (value != null) {
                    setState(() => _registrationDeadline = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _seatsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'عدد المقاعد',
                        prefixIcon: Icon(Icons.event_seat_rounded),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'أدخل العدد' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'السعر',
                        prefixIcon: Icon(Icons.payments_rounded),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'أدخل السعر' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _status,
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('active')),
                  DropdownMenuItem(
                    value: 'registration_closed',
                    child: Text('registration_closed'),
                  ),
                  DropdownMenuItem(value: 'ended', child: Text('ended')),
                  DropdownMenuItem(value: 'cancelled', child: Text('cancelled')),
                ],
                onChanged: (value) => setState(() => _status = value ?? 'active'),
                decoration: const InputDecoration(
                  labelText: 'الحالة',
                  prefixIcon: Icon(Icons.flag_circle_rounded),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'إنشاء الحدث',
                icon: Icons.add_task_rounded,
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
