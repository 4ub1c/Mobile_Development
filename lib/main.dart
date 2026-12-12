import 'package:flutter/material.dart';
import 'screens/dog_gallery_screen/dog_gallery_screen_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DogGalleryApp());
}

class DogGalleryApp extends StatelessWidget {
  const DogGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лабораторка 6. Галерея собак',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DogGalleryScreenProvider(),
    );
  }
}
