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
        // ФИО
        appBar: AppBar(
          title: const Text('Скажепов Александр Владимирович'),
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

  // Список URL картинок из поисковика
  static const List<String> _imageUrls = [
    'https://avatars.mds.yandex.net/i?id=eded0ecd07a073c353a29930cb1cb546_l-5244715-images-thumbs&n=13',  
    'https://avatars.mds.yandex.net/i?id=6effdfdd1d305f9bf0b83d1a585245aa_l-5089039-images-thumbs&n=13', 
    'https://avatars.mds.yandex.net/i?id=0b8caa3e1bc38b67cca7572517647442_l-5041987-images-thumbs&n=13',  
    'https://avatars.mds.yandex.net/i?id=8787f6a3c1e7ff1bd2858da7c0b684412e79dde8-9065925-images-thumbs&n=13',  
    'https://avatars.mds.yandex.net/i?id=494ff27a7ed83edc11cb3802c35b365f_l-4666607-images-thumbs&n=13',
    'https://avatars.mds.yandex.net/i?id=1b46bf9d94053867c856b7feb49fd0b1_l-3689421-images-thumbs&n=13',   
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

// Виджет Wrap
class MyWrap extends StatelessWidget {
  const MyWrap({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16.0,    // горизонтальный отступ
      runSpacing: 16.0, // вертикальный отступ 
      alignment: WrapAlignment.center, // выравнивание элементов по горизонтали
      crossAxisAlignment: WrapCrossAlignment.center,
      children: List.generate(6, (index) {
        return MyImageCard(
          imageUrl: MyHomePage._imageUrls[index],
          caption: MyHomePage._captions[index],
          index: index,
        );
      }),
    );
  }
}

// Контейнер с картинкой из интернета
class MyImageCard extends StatelessWidget {
  final String imageUrl;
  final String caption;
  final int index;

  const MyImageCard({
    super.key,
    required this.imageUrl,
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
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: palette[index % palette.length],
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.indigo.shade200, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Картинка из интернета
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.network(
              imageUrl,
              width: 120,
              height: 100,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const SizedBox(
                  width: 120,
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                width: 120,
                height: 100,
                child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
              ),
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