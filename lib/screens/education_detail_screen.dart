import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(education.title),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(education.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.place_outlined, size: 18),
                  label: Text(education.educationLoc),
                ),
                if (education.isOngoing)
                  const Chip(
                    avatar: Icon(Icons.hourglass_top, size: 18),
                    label: Text('Ongoing'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _EducationRow(label: 'ID', value: education.id?.toString() ?? '-'),
            _EducationRow(label: 'Title', value: education.title),
            _EducationRow(label: 'Lokasi', value: education.educationLoc),
            _EducationRow(
              label: 'Mulai',
              value: formatDate(education.startedAt),
            ),
            _EducationRow(
              label: 'Selesai',
              value: education.isOngoing
                  ? 'Masih berlangsung'
                  : formatDate(education.endedAt),
            ),
            _EducationRow(
              label: 'Ongoing',
              value: education.isOngoing ? 'Ya' : 'Tidak',
            ),
          ],
        ),
      ),
    );
  }
}

class _EducationRow extends StatelessWidget {
  const _EducationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = value.trim().isEmpty ? '-' : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: theme.textTheme.labelLarge),
          ),
          Expanded(child: Text(display, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
