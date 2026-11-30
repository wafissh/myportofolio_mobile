import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/utils/media_url.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseUrl = context.read<ApiClient>().baseUrl;
    final rawImage = project.thumbnail.isNotEmpty
        ? project.thumbnail
        : project.thumbnailUrl;
    final imageUrl = resolveMediaUrl(rawImage, baseUrl);
    final tech = project.techStackNames.join(', ');

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 220,
                    color: theme.colorScheme.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(project.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (project.role.isNotEmpty)
                  Chip(
                    avatar: const Icon(Icons.badge_outlined, size: 18),
                    label: Text(project.role),
                  ),
                if (project.isFeatured)
                  const Chip(
                    avatar: Icon(Icons.star, size: 18, color: Colors.amber),
                    label: Text('Featured'),
                  ),
                for (final name in project.techStackNames)
                  Chip(
                    avatar: const Icon(Icons.code, size: 18),
                    label: Text(name),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Deskripsi', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(project.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            _DetailRow(label: 'ID', value: project.id ?? '-'),
            _DetailRow(label: 'Slug', value: project.slug),
            _DetailRow(label: 'Role', value: project.role),
            _DetailRow(
              label: 'Project URL',
              value: project.projectUrl,
              selectable: true,
              highlight: true,
            ),
            _DetailRow(label: 'Thumbnail', value: project.thumbnail),
            _DetailRow(label: 'Tech Stack', value: tech),
            _DetailRow(
              label: 'Featured',
              value: project.isFeatured ? 'Ya' : 'Tidak',
            ),
            _DetailRow(label: 'Stars', value: '${project.starCount}'),
            _DetailRow(
              label: 'Starred By',
              value: project.starredByNames.isEmpty
                  ? '-'
                  : project.starredByNames,
            ),
            _DetailRow(
              label: 'Anda Star?',
              value: project.isStarred ? 'Ya' : 'Tidak',
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.selectable = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool selectable;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = value.trim().isEmpty ? '-' : value;
    final style = highlight
        ? theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.primary)
        : theme.textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: theme.textTheme.labelLarge),
          ),
          Expanded(
            child: selectable
                ? SelectableText(display, style: style)
                : Text(display, style: style),
          ),
        ],
      ),
    );
  }
}
