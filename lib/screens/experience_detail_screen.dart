import 'package:material_ui/material_ui.dart';

import '../models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (experience.thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  experience.thumbnail,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 120,
                    child: Center(child: Icon(Icons.broken_image, size: 48)),
                  ),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('Category', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(experience.categoryLabel),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(experience.description),
            const SizedBox(height: 16),
            Text('Started At', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            SelectableText(experience.startedAt),
            if (experience.startedAtDisplay.isNotEmpty)
              Text('Display: ${experience.startedAtDisplay}'),
            const SizedBox(height: 16),
            Text('Ended At', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            SelectableText(experience.endedAt ?? 'null (ongoing)'),
            if (experience.endedAtDisplay.isNotEmpty)
              Text('Display: ${experience.endedAtDisplay}'),
            const SizedBox(height: 16),
            Text(
              'Thumbnail URL',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SelectableText(
              experience.thumbnail.isEmpty
                  ? 'Not available'
                  : experience.thumbnail,
            ),
            const SizedBox(height: 16),
            Text('ID', style: Theme.of(context).textTheme.titleSmall),
            SelectableText(experience.id ?? 'Not available'),
            const SizedBox(height: 16),
            Text('Status: ${experience.isOngoing ? "Ongoing" : "Completed"}'),
            Text('Star count: ${experience.starCount}'),
            Text(
              'Starred by me: ${experience.isStarred ? "Yes" : "No"}',
            ),
            Text(
              'Starred by: ${experience.starredByNames.isEmpty ? "No one yet" : experience.starredByNames}',
            ),
          ],
        ),
      ),
    );
  }
}
