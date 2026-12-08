import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';
import '../roulette/vinyl_disc.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();

    _packageInfo = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About VinylStack')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: VinylDisc(size: 140)),

            const SizedBox(height: 24),

            Text(
              'VinylStack',
              textAlign: TextAlign.center,
              style: theme.textTheme.displayMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Collect. Listen. Remember.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            const Text(
              'A personal vinyl collection and listening '
              'diary for music lovers. Discover albums, '
              'organize your records and remember '
              'every listening moment.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (context, snapshot) {
                final info = snapshot.data;

                return Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('Version'),
                        subtitle: Text(
                          info?.version ??
                              (snapshot.hasError
                                  ? 'Unavailable'
                                  : 'Loading...'),
                        ),
                      ),

                      ListTile(
                        leading: const Icon(Icons.build_outlined),
                        title: const Text('Build Number'),
                        subtitle: Text(info?.buildNumber ?? '—'),
                      ),

                      const ListTile(
                        leading: Icon(Icons.cloud_outlined),
                        title: Text('Environment'),
                        subtitle: Text(Env.name),
                      ),

                      const ListTile(
                        leading: Icon(Icons.person_outline),
                        title: Text('Developer'),
                        subtitle: Text('Zhandarbek Mereke'),
                      ),

                      const ListTile(
                        leading: Icon(Icons.school_outlined),
                        title: Text('Course'),
                        subtitle: Text('Mobile Development — Final Project'),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            Card(
              child: Column(
                children: [
                  const ListTile(
                    title: Text('Music Catalogue'),
                    subtitle: Text('MusicBrainz'),
                  ),

                  const ListTile(
                    title: Text('Album Artwork'),
                    subtitle: Text('Cover Art Archive'),
                  ),

                  const ListTile(
                    title: Text('Collection Backend'),
                    subtitle: Text('MockAPI'),
                  ),

                  ListTile(
                    title: const Text('Open Source Licenses'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: 'VinylStack',
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Made for the love of music.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
