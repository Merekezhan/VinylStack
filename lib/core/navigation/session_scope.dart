import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../api/api_client_factory.dart';
import '../storage/secure_store.dart';
import '../storage/catalogue_cache.dart';

import '../../features/auth/auth_notifier.dart';

import '../../features/catalogue/album_repository.dart';
import '../../features/catalogue/catalogue_notifier.dart';
import '../../features/catalogue/fake_album_repository.dart';
import '../../features/catalogue/http_album_repository.dart';
import '../../features/catalogue/cached_album_repository.dart';

import '../../features/collection/collection_repository.dart';
import '../../features/collection/collection_notifier.dart';
import '../../features/collection/fake_collection_repository.dart';
import '../../features/collection/http_collection_repository.dart';

import '../../features/roulette/roulette_notifier.dart';
import '../../features/roulette/roulette_picker.dart';

import '../../features/artwork/itunes_repository.dart';
import '../../features/artwork/http_itunes_repository.dart';
import '../../features/artwork/fake_itunes_repository.dart';

import 'app_shell.dart';

class SessionScope extends StatefulWidget {
  const SessionScope({
    super.key,
    required this.useFakes,
    required this.secureStore,
  });

  final bool useFakes;
  final SecureStore secureStore;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  ApiClient? _catalogueClient;
  ApiClient? _collectionClient;
  ApiClient? _itunesClient;

  late final AlbumRepository _albumRepository;
  late final CollectionRepository _collectionRepository;
  late final ItunesRepository _itunesRepository;

  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();

    if (widget.useFakes) {
      _albumRepository = FakeAlbumRepository();
      _collectionRepository = FakeCollectionRepository();
      _itunesRepository = FakeItunesRepository();
    } else {
      final auth = context.read<AuthNotifier>();

      final catalogueClient = ApiClientFactory.catalogue(widget.secureStore);

      final collectionClient = ApiClientFactory.collection(
        widget.secureStore,
        onUnauthorized: auth.handleUnauthorized,
      );

      final itunesClient = ApiClientFactory.itunes(widget.secureStore);

      _catalogueClient = catalogueClient;
      _collectionClient = collectionClient;
      _itunesClient = itunesClient;

      _albumRepository = CachedAlbumRepository(
        HttpAlbumRepository(catalogueClient),
        CatalogueCache(),
      );

      _collectionRepository = HttpCollectionRepository(collectionClient);

      _itunesRepository = HttpItunesRepository(itunesClient);
    }
  }

  @override
  void dispose() {
    _catalogueClient?.close();
    _collectionClient?.close();
    _itunesClient?.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ItunesRepository>.value(value: _itunesRepository),

        ChangeNotifierProvider(
          create: (_) {
            final notifier = CatalogueNotifier(_albumRepository);

            unawaited(notifier.load());

            return notifier;
          },
        ),

        ChangeNotifierProvider(
          create: (_) {
            final notifier = CollectionNotifier(_collectionRepository);

            unawaited(notifier.load());

            return notifier;
          },
        ),

        ChangeNotifierProvider(
          create: (_) => RouletteNotifier(RoulettePicker()),
        ),
      ],

      child: NavigatorPopHandler<Object?>(
        onPopWithResult: (result) {
          _navigatorKey.currentState?.pop(result);
        },
        child: Navigator(
          key: _navigatorKey,
          onGenerateRoute: (settings) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const AppShell(),
            );
          },
        ),
      ),
    );
  }
}
