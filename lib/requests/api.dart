import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dog_images_response.dart';

// Класс для выполнения HTTP-запросов к Dog CEO API
class DogApi {
  static const String _endpoint =
      'https://dog.ceo/api/breeds/image/random/10';

  // Выполняет GET-запрос и возвращает десять случайных изображений
  Future<DogImagesResponse> getDogImages() async {
    final Uri url = Uri.parse(_endpoint);

    final http.Response response;
    try {
      response = await http.get(url).timeout(
            const Duration(seconds: 20),
          );
    } on TimeoutException {
      throw Exception(
        'Превышено время ожидания ответа. Проверьте подключение к интернету.',
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Ошибка HTTP: сервер вернул код ${response.statusCode}.',
      );
    }

    final dynamic decodedJson = jsonDecode(utf8.decode(response.bodyBytes));

    if (decodedJson is! Map<String, dynamic>) {
      throw const FormatException(
        'Сервер вернул некорректный JSON-объект.',
      );
    }

    final DogImagesResponse result =
        DogImagesResponse.fromJson(decodedJson);

    if (result.imageUrls.isEmpty) {
      throw Exception('Сервер не вернул изображения. Попробуйте ещё раз.');
    }

    return result;
  }
}
