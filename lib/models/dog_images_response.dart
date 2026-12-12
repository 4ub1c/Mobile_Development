class DogImagesResponse {
  final List<String> imageUrls;
  final String status;

  const DogImagesResponse({
    required this.imageUrls,
    required this.status,
  });

  // Создаёт объект Dart на основе JSON, полученного от API
  factory DogImagesResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawImages = json['message'];
    final dynamic rawStatus = json['status'];

    if (rawImages is! List) {
      throw const FormatException(
        'В ответе API отсутствует список изображений.',
      );
    }

    final List<String> images = rawImages
        .whereType<String>()
        .where((String url) => url.trim().isNotEmpty)
        .toList();

    final String responseStatus =
        rawStatus is String ? rawStatus : 'unknown';

    if (responseStatus != 'success') {
      throw FormatException('API вернул статус: $responseStatus');
    }

    return DogImagesResponse(
      imageUrls: images,
      status: responseStatus,
    );
  }

  // Преобразует объект Dart обратно в JSON
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'message': imageUrls,
      'status': status,
    };
  }
}
