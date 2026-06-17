import 'package:flutter/material.dart';

import '../api/catalog_api.dart';
import '../api/requests_api.dart';
import 'account/account_store.dart';
import 'booking_store.dart';
import 'main_screen.dart';

class BookingFlowScreen extends StatefulWidget {
  final String serviceName;
  final String providerName;
  final Color accentColor;

  const BookingFlowScreen({
    super.key,
    required this.serviceName,
    required this.providerName,
    required this.accentColor,
  });

  @override
  State<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends State<BookingFlowScreen> {
  static const List<String> _timeSlots = [
    '09:00 ص',
    '12:00 م',
    '03:00 م',
    '06:00 م',
  ];

  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late final List<DateTime> _availableDates;

  int _currentStep = 0;
  int _selectedDateIndex = 0;
  int _selectedTimeIndex = 0;
  String? _selectedPaymentMethodId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _availableDates = List.generate(
      5,
      (index) => DateTime.now().add(Duration(days: index + 1)),
    );

    if (accountStore.paymentMethods.isNotEmpty) {
      _selectedPaymentMethodId = accountStore.selectedPaymentMethodId;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];

    return '${weekdays[date.weekday - 1]} ${date.day} ${months[date.month - 1]}';
  }

  void _goBack() {
    if (_currentStep == 0) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _currentStep -= 1;
    });
  }

  void _goNext() {
    if (_isSubmitting) return;

    if (_currentStep < 3) {
      setState(() {
        _currentStep += 1;
      });
      return;
    }

    _confirmBooking();
  }

  Future<void> _confirmBooking() async {
    final address = _addressController.text.trim();
    final paymentMethods = accountStore.paymentMethods;

    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب العنوان يدويًا أولًا')),
      );
      return;
    }

    if (paymentMethods.isEmpty || _selectedPaymentMethodId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف طريقة دفع أولًا')),
      );
      return;
    }

    final selectedPaymentMethod = paymentMethods.firstWhere(
      (item) => item.id == _selectedPaymentMethodId,
      orElse: () => paymentMethods.first,
    );
    final selectedDate = _availableDates[_selectedDateIndex];
    final scheduleLabel =
        '${_formatDate(selectedDate)} - ${_timeSlots[_selectedTimeIndex]}';
    final scheduledAt = _scheduledAt(selectedDate, _selectedTimeIndex);

    setState(() {
      _isSubmitting = true;
    });

    late final BookingRecord createdBooking;
    try {
      final services = await catalogApi.getServices();
      createdBooking = await requestsApi.createUserRequest(
        serviceName: widget.serviceName,
        providerName: widget.providerName,
        address: address,
        scheduledAt: scheduledAt,
        scheduleLabel: scheduleLabel,
        paymentLabel:
            '${selectedPaymentMethod.title} ${selectedPaymentMethod.subtitle}',
        note: _noteController.text.trim().isEmpty
            ? 'Ø¨Ø¯ÙˆÙ† Ù…Ù„Ø§Ø­Ø¸Ø§Øª'
            : _noteController.text.trim(),
        services: services,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
      return;
    }

    bookingStore.addBooking(
      BookingRecord(
        remoteId: createdBooking.remoteId,
        serviceName: widget.serviceName,
        providerName: widget.providerName,
        scheduleLabel: scheduleLabel,
        addressLabel: 'العنوان اليدوي',
        addressDetails: address,
        paymentLabel:
            '${selectedPaymentMethod.title} ${selectedPaymentMethod.subtitle}',
        note: _noteController.text.trim().isEmpty
            ? 'بدون ملاحظات'
            : _noteController.text.trim(),
        status: 'قيد التأكيد',
        statusColor: const Color(0xFFE65100),
        accentColor: widget.accentColor,
        createdAt: DateTime.now(),
      ),
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تأكيد حجز ${widget.serviceName} مع ${widget.providerName}'),
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen(initialIndex: 1)),
      (route) => false,
    );
  }

  DateTime _scheduledAt(DateTime date, int timeIndex) {
    final hour = switch (timeIndex) {
      0 => 9,
      1 => 12,
      2 => 15,
      _ => 18,
    };
    return DateTime(date.year, date.month, date.day, hour);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('احجز الآن'),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: accountStore,
        builder: (context, child) {
          final methods = accountStore.paymentMethods;

          if (methods.isNotEmpty &&
              _selectedPaymentMethodId != null &&
              !methods.any((item) => item.id == _selectedPaymentMethodId)) {
            _selectedPaymentMethodId = methods.first.id;
          }

          return Stepper(
            currentStep: _currentStep,
            onStepCancel: _goBack,
            onStepContinue: _goNext,
            type: StepperType.vertical,
            controlsBuilder: (context, details) {
              final isLastStep = _currentStep == 3;

              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: details.onStepContinue,
                        child: Text(isLastStep ? 'تأكيد الحجز' : 'التالي'),
                      ),
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: const Text('رجوع'),
                      ),
                    ],
                  ],
                ),
              );
            },
            steps: [
              Step(
                title: const Text('العنوان اليدوي'),
                state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                isActive: _currentStep >= 0,
                content: _SectionCard(
                  title: 'اكتب العنوان يدويًا بدون اختيار من العناوين المحفوظة',
                  child: TextFormField(
                    controller: _addressController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'العنوان بالتفصيل',
                      hintText: 'الحي، الشارع، رقم العمارة، الدور، الشقة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ),
              Step(
                title: const Text('الموعد'),
                state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                isActive: _currentStep >= 1,
                content: _SectionCard(
                  title: 'حدد اليوم والوقت المناسبين',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'اليوم',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          _availableDates.length,
                          (index) {
                            final isSelected = _selectedDateIndex == index;
                            final date = _availableDates[index];
                            return ChoiceChip(
                              label: Text(_formatDate(date)),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _selectedDateIndex = index;
                                });
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'الوقت',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          _timeSlots.length,
                          (index) {
                            return ChoiceChip(
                              label: Text(_timeSlots[index]),
                              selected: _selectedTimeIndex == index,
                              onSelected: (_) {
                                setState(() {
                                  _selectedTimeIndex = index;
                                });
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات إضافية',
                          border: OutlineInputBorder(),
                          hintText: 'اكتب أي تفاصيل مهمة للفني',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Step(
                title: const Text('الدفع'),
                state: _currentStep > 2 ? StepState.complete : StepState.indexed,
                isActive: _currentStep >= 2,
                content: _SectionCard(
                  title: 'اختر طريقة الدفع',
                  child: methods.isEmpty
                      ? const Text('لا توجد طرق دفع محفوظة')
                      : Column(
                          children: methods
                              .map(
                                (method) => _SelectableListTile(
                                  title: method.title,
                                  subtitle: method.subtitle,
                                  leading: Icon(method.icon),
                                  selected: _selectedPaymentMethodId == method.id,
                                  accentColor: widget.accentColor,
                                  onTap: () {
                                    setState(() {
                                      _selectedPaymentMethodId = method.id;
                                    });
                                  },
                                ),
                              )
                              .toList(),
                      ),
                ),
              ),
              Step(
                title: const Text('مراجعة'),
                state: StepState.indexed,
                isActive: _currentStep >= 3,
                content: _SectionCard(
                  title: 'راجع الطلب قبل التأكيد',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryLine(label: 'الخدمة', value: widget.serviceName),
                      _SummaryLine(label: 'الفني', value: widget.providerName),
                      _SummaryLine(
                        label: 'العنوان',
                        value: _addressController.text.trim().isEmpty
                            ? 'لم يتم إدخال العنوان بعد'
                            : _addressController.text.trim(),
                      ),
                      _SummaryLine(
                        label: 'الموعد',
                        value:
                            '${_formatDate(_availableDates[_selectedDateIndex])} - ${_timeSlots[_selectedTimeIndex]}',
                      ),
                      _SummaryLine(
                        label: 'الدفع',
                        value: methods.isEmpty
                            ? 'لا توجد طريقة دفع محفوظة'
                            : methods
                                .firstWhere(
                                  (item) => item.id == _selectedPaymentMethodId,
                                  orElse: () => methods.first,
                                )
                                .title,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _noteController.text.trim().isEmpty
                            ? 'لا توجد ملاحظات إضافية.'
                            : _noteController.text.trim(),
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SelectableListTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _SelectableListTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.accentColor,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected ? accentColor.withValues(alpha: 0.08) : const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? accentColor : Colors.grey.shade200,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: leading ??
            CircleAvatar(
              backgroundColor: accentColor.withValues(alpha: 0.12),
              child: Icon(Icons.location_on_outlined, color: accentColor),
            ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: selected
            ? Icon(Icons.check_circle, color: accentColor)
            : const Icon(Icons.chevron_left),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryLine({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }
}
