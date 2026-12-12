import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../requests/api.dart';
import 'dog_gallery_state.dart';

// Cubit управляет загрузкой изображений собак из REST API
class DogGalleryCubit extends Cubit<DogGalleryState> {
  final DogApi _api;

  DogGalleryCubit(this._api) : super(const DogGalleryLoadingState());

  // Выполняет запрос и переключает экран в одно из трёх состояний
  Future<void> loadData() async {
    emit(const DogGalleryLoadingState());

    try {
      final data = await _api.getDogImages();
      emit(DogGalleryLoadedState(data: data));
    } catch (error) {
      final String message = error
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('FormatException: ', '');

      emit(DogGalleryErrorState(message: message));
    }
  }
}
