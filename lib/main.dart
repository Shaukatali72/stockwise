// Use the SDK Material facade for cross-version Flutter compatibility.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'features/workspace/data/repository.dart';
import 'features/workspace/domain/config.dart';
import 'features/workspace/presentation/workspace_cubit.dart';
import 'features/workspace/presentation/workspace_page.dart';

void main() {
  const endpoint = String.fromEnvironment('API_URL');
  const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
  runApp(
    PortfolioApp(
      repository: endpoint.isEmpty
          ? DemoRepository()
          : ApiRepository(Uri.parse(endpoint), token, http.Client()),
      demo: endpoint.isEmpty,
    ),
  );
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({required this.repository, this.demo = true, super.key});
  final WorkspaceRepository repository;
  final bool demo;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: appName,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: accent),
      scaffoldBackgroundColor: const Color(0xFFF6F7FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF6F7FA),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
      ),
    ),
    home: BlocProvider(
      create: (_) => WorkspaceCubit(repository)..load(),
      child: WorkspacePage(demo: demo),
    ),
  );
}
