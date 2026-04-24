// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/thread_repository.dart';
import 'domain/usecases/fetch_thread_usecase.dart';
import 'presentation/providers/thread_provider.dart';
import 'presentation/screens/thread_screen.dart';

void main() {
  runApp(const HnThreadExplorerApp());
}

class HnThreadExplorerApp extends StatelessWidget {
  const HnThreadExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ThreadRepository>(create: (_) => HnThreadRepository(),),
        ProxyProvider<ThreadRepository, FetchThreadUseCase>(update: (_, repo, __) =>
            FetchThreadUseCase(repo),),
        ChangeNotifierProxyProvider<FetchThreadUseCase, ThreadProvider>(
          create: (context) => ThreadProvider(context.read<FetchThreadUseCase>(),
          ),
          update: (_, useCase, previous) => previous ?? ThreadProvider(useCase),
        ),
      ],
      child: MaterialApp(
        title: 'HN Thread Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF6600),
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFF6600),
            foregroundColor: Colors.white,
          ),
          scaffoldBackgroundColor: Colors.white,
        ),
        home: const ThreadScreen(),
      ),
    );
  }
}
