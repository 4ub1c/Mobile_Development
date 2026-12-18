import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лабораторная 2. Компоновка виджетов',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        // AppBar с указанием своего ФИО 
        appBar: AppBar(
          title: const Text('Скажепов Александр Владимирович'),
          centerTitle: true,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        body: const MyHomePage(),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  static const List<String> _imagePaths = [
    'assets/images/pixelart1.jpg', 
    'assets/images/pixelart2.jpg', 
    'assets/images/pixelart3.jpg', 
    'assets/images/pixelart4.jpg', 
    'assets/images/pixelart5.jpg', 
    'assets/images/pixelart6.jpg', 
  ];

  // Подписи под картинками
  static const List<String> _captions = [
    'Картинка 1',
    'Картинка 2',
    'Картинка 3',
    'Картинка 4',
    'Картинка 5',
    'Картинка 6',
  ];

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: MyWrap(),
      ),
    );
  }
}

// Виджет Wrap раскладывает контейнеры строками
class MyWrap extends StatelessWidget {
  const MyWrap({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16.0,    // горизонтальный отступ между контейнерами
      runSpacing: 16.0, // вертикальный отступ между строками Wrap
      alignment: WrapAlignment.center, // выравнивание элементов по горизонтали
      crossAxisAlignment: WrapCrossAlignment.center,
      children: List.generate(6, (index) {
        return MyImageCard(
          imagePath: MyHomePage._imagePaths[index],
          caption: MyHomePage._captions[index],
          index: index,
        );
      }),
    );
  }
}

class MyImageCard extends StatelessWidget {
  final String imagePath;
  final String caption;
  final int index;

  const MyImageCard({
    super.key,
    required this.imagePath,
    required this.caption,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final palette = [
      Colors.indigo.shade100,
      Colors.teal.shade100,
      Colors.amber.shade100,
      Colors.pink.shade100,
      Colors.green.shade100,
      Colors.deepOrange.shade100,
    ];

    return Container(
      width: 140,
      height: 180,
      // Отступ внутри контейнера
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: palette[index % palette.length],
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.indigo.shade200, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.asset(
              imagePath,
              width: 120,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            caption,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
