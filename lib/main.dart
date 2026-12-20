import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:testapp/news_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testapp/provider/reader_provider.dart';
import 'package:testapp/provider/news_provider.dart';
import 'package:testapp/services/news_service.dart';
import 'package:testapp/provider/theme_provider.dart';
import 'package:testapp/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => ReaderProvider(prefs)),
        Provider(create: (_) => NewsService()),
        ChangeNotifierProvider(
          create: (context) =>
              NewsProvider(context.read<NewsService>())..loadTopNews(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;
    return MaterialApp(
      title: 'Monolith',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const MainNavigationScreen(),
    );
  }
}
