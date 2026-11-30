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
              Text('Tampilan: ${experience.startedAtDisplay}'),
            const SizedBox(height: 16),
            Text('Ended At', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            SelectableText(experience.endedAt ?? 'null (masih berlangsung)'),
            if (experience.endedAtDisplay.isNotEmpty)
              Text('Tampilan: ${experience.endedAtDisplay}'),
            const SizedBox(height: 16),
            Text(
              'URL Thumbnail',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SelectableText(
              experience.thumbnail.isEmpty
                  ? 'Tidak tersedia'
                  : experience.thumbnail,
            ),
            const SizedBox(height: 16),
            Text('ID', style: Theme.of(context).textTheme.titleSmall),
            SelectableText(experience.id ?? 'Tidak tersedia'),
            const SizedBox(height: 16),
            Text('Status: ${experience.isOngoing ? "Berlangsung" : "Selesai"}'),
            Text('Jumlah bintang: ${experience.starCount}'),
            Text(
              'Saya memberi bintang: ${experience.isStarred ? "Ya" : "Tidak"}',
            ),
            Text(
              'Diberi bintang oleh: ${experience.starredByNames.isEmpty ? "Belum ada" : experience.starredByNames}',
            ),
          ],
        ),
      ),
    );
  }
}
