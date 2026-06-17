import 'package:flutter/material.dart';

import '../booking_flow_screen.dart';

class ServiceProvider {
  final String name;
  final String imageUrl;
  final double rating;
  final int completedJobs;

  const ServiceProvider({
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.completedJobs,
  });
}

class ServiceTemplateScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final String description;
  final List<String> tasks;
  final List<ServiceProvider> providers;

  const ServiceTemplateScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.description,
    required this.tasks,
    required this.providers,
  });

  @override
  State<ServiceTemplateScreen> createState() => _ServiceTemplateScreenState();
}

class _ServiceTemplateScreenState extends State<ServiceTemplateScreen> {
  int _selectedProviderIndex = 0;

  @override
  Widget build(BuildContext context) {
    final selectedProviderIndex =
        widget.providers.isEmpty ? 0 : _selectedProviderIndex.clamp(0, widget.providers.length - 1).toInt();
    final selectedProvider =
        widget.providers.isEmpty ? null : widget.providers[selectedProviderIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                  child: Icon(widget.icon, color: widget.accentColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.description,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'أبرز الأعمال',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 10),
          ...widget.tasks.map(
            (task) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: widget.accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(task)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'الفنيين المتاحين',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 10),
          if (widget.providers.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Text('لا يوجد فنيون متاحون لهذه الخدمة الآن'),
            )
          else
            ...widget.providers.asMap().entries.map(
              (entry) {
                final index = entry.key;
                final provider = entry.value;
                final isSelected = index == _selectedProviderIndex;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? widget.accentColor.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? widget.accentColor : Colors.grey.shade200,
                      width: isSelected ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.network(
                          provider.imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return CircleAvatar(
                              radius: 24,
                              backgroundColor: widget.accentColor.withValues(alpha: 0.15),
                              child: Icon(Icons.person, color: widget.accentColor),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'تقييم ${provider.rating} • ${provider.completedJobs} خدمة',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedProviderIndex = index;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم اختيار ${provider.name} لخدمة ${widget.title}'),
                            ),
                          );
                        },
                        child: Text(isSelected ? 'محدد' : 'اختيار'),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 8),
          if (selectedProvider != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: widget.accentColor.withValues(alpha: 0.18)),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_outlined, color: widget.accentColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'الفني المختار: ${selectedProvider.name}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
                    onPressed: widget.providers.isEmpty
                  ? null
                  : () {
                      final provider = widget.providers[selectedProviderIndex];
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingFlowScreen(
                            serviceName: widget.title,
                            providerName: provider.name,
                            accentColor: widget.accentColor,
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.calendar_month),
              label: const Text('احجز الآن'),
            ),
          ),
        ],
      ),
    );
  }
}
