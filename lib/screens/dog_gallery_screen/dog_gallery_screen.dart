import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/dog_gallery_cubit.dart';
import 'cubit/dog_gallery_state.dart';

// Главный экран приложения
class DogGalleryScreen extends StatelessWidget {
  const DogGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Галерея собак'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Загрузить другие изображения',
            onPressed: () => context.read<DogGalleryCubit>().loadData(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<DogGalleryCubit, DogGalleryState>(
        builder: (context, state) {
          if (state is DogGalleryLoadingState) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загружаем изображения...'),
                ],
              ),
            );
          }

          if (state is DogGalleryLoadedState) {
            return _buildLoadedList(context, state);
          }

          if (state is DogGalleryErrorState) {
            return _buildError(context, state.message);
          }

          return const Center(
            child: Text('Неизвестное состояние экрана.'),
          );
        },
      ),
    );
  }

  Widget _buildLoadedList(
    BuildContext context,
    DogGalleryLoadedState state,
  ) {
    final List<String> images = state.data.imageUrls;

    return RefreshIndicator(
      onRefresh: () => context.read<DogGalleryCubit>().loadData(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        itemCount: images.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Получено изображений: ${images.length}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }

          final int imageIndex = index - 1;
          final String imageUrl = images[imageIndex];
          final String breedName = _getBreedName(imageUrl);

          return Card(
            clipBehavior: Clip.antiAlias,
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade100,
                    foregroundColor: Colors.deepPurple.shade800,
                    child: Text('${imageIndex + 1}'),
                  ),
                  title: Text(breedName),
                  subtitle: Text(
                    'Изображение ${imageIndex + 1} из ${images.length}',
                  ),
                  trailing: const Icon(Icons.pets),
                ),
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }

                      final int? expectedBytes =
                          loadingProgress.expectedTotalBytes;
                      final int loadedBytes =
                          loadingProgress.cumulativeBytesLoaded;
                      final double? progress = expectedBytes == null
                          ? null
                          : loadedBytes / expectedBytes;

                      return Center(
                        child: CircularProgressIndicator(value: progress),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.broken_image_outlined, size: 42),
                            SizedBox(height: 8),
                            Text('Не удалось загрузить изображение'),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Не удалось загрузить изображения',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => context.read<DogGalleryCubit>().loadData(),
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить запрос'),
            ),
          ],
        ),
      ),
    );
  }

  // Получает название породы из пути URL, если оно присутствует
  String _getBreedName(String imageUrl) {
    final Uri? uri = Uri.tryParse(imageUrl);
    if (uri == null) {
      return 'Собака';
    }

    final List<String> segments = uri.pathSegments;
    final int breedsIndex = segments.indexOf('breeds');

    if (breedsIndex == -1 || breedsIndex + 1 >= segments.length) {
      return 'Собака';
    }

    final String rawName = segments[breedsIndex + 1];
    final List<String> words = rawName.split('-');

    return words
        .where((String word) => word.isNotEmpty)
        .map(
          (String word) =>
              '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
