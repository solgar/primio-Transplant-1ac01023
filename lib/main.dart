import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repositories/music_repository.dart';
import 'repositories/library_repository.dart';
import 'services/music_service.dart';
import 'services/library_service.dart';
import 'providers/player_provider.dart';
import 'providers/library_provider.dart';
import 'providers/search_provider.dart';
import 'router/app_router.dart';
import 'theme/theme.dart';

void main() {
  runApp(const XiloApp());
}


class XiloApp extends StatelessWidget {
  const XiloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => MusicRepository()),
        Provider(create: (_) => LibraryRepository()),
        Provider(
          create: (ctx) => MusicService(repository: ctx.read<MusicRepository>()),
        ),
        Provider(
          create: (ctx) => LibraryService(repository: ctx.read<LibraryRepository>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => PlayerProvider(service: ctx.read<MusicService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => LibraryProvider(service: ctx.read<LibraryService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => SearchProvider(service: ctx.read<MusicService>()),
        ),
      ],
      child: MaterialApp.router(
        title: 'Transplant',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}