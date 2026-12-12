import '../../../models/dog_images_response.dart';

// Базовое состояние экрана галереи.
abstract class DogGalleryState {
  const DogGalleryState();
}

// Изображения загружаются с сервера.
class DogGalleryLoadingState extends DogGalleryState {
  const DogGalleryLoadingState();
}

// Изображения успешно получены.
class DogGalleryLoadedState extends DogGalleryState {
  final DogImagesResponse data;

  const DogGalleryLoadedState({required this.data});
}

// Во время запроса или обработки ответа произошла ошибка.
class DogGalleryErrorState extends DogGalleryState {
  final String message;

  const DogGalleryErrorState({required this.message});
}
