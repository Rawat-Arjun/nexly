import 'package:flutter/material.dart';

import '../../data/datasources/mock_queue_data_source.dart';
import '../../domain/entities/queue_ticket.dart';
import '../../domain/entities/clinic.dart';
import 'clinic_category_filter.dart';
import 'clinic_card.dart';

class ClinicListSection extends StatelessWidget {
  const ClinicListSection({
    required this.clinics,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onClinicSelected,
    required this.queueDataSource,
    super.key,
  });

  final List<Clinic> clinics;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<Clinic> onClinicSelected;
  final MockQueueDataSource queueDataSource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clinics near you',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF183B35),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Care that fits into your day',
                    style: TextStyle(color: Color(0xFF7C8D89), fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              '${clinics.length} ${clinics.length == 1 ? 'clinic' : 'clinics'}',
              style: const TextStyle(
                color: Color(0xFF648079),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClinicCategoryFilter(
          categories: categories,
          selectedCategory: selectedCategory,
          onSelected: onCategorySelected,
        ),
        const SizedBox(height: 16),
        if (clinics.isEmpty)
          const _EmptyClinicState()
        else
          ...clinics.map(
            (clinic) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: StreamBuilder<List<QueueTicket>>(
                stream: queueDataSource.watchQueue(clinic),
                initialData: queueDataSource.queueForClinic(clinic),
                builder: (context, _) => ClinicCard(
                  clinic: clinic,
                  waitingCount: clinic.isOpen
                      ? queueDataSource.waitingCountFor(clinic)
                      : null,
                  estimatedWaitMinutes: queueDataSource
                      .estimatedWaitMinutesForQueue(clinic),
                  onTap: () => onClinicSelected(clinic),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyClinicState extends StatelessWidget {
  const _EmptyClinicState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7EEEB)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: Color(0xFF76A49A),
            size: 34,
          ),
          const SizedBox(height: 12),
          Text(
            'No clinics found',
            style: theme.textTheme.titleMedium?.copyWith(
              color: const Color(0xFF183B35),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Try another clinic, doctor, or specialty.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF7C8D89), fontSize: 13),
          ),
        ],
      ),
    );
  }
}
