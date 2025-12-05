import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/news_api_service.dart';
import 'viewmodels/news_view_model.dart';
import 'screens/news_list_screen.dart';

void main() {
  runApp(const NewsApp());
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NewsViewModel(NewsApiService())),
      ],
      child: MaterialApp(
        title: 'News',
        theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: false),
        home: const NewsListScreen(),
      ),
    );
  }
}
