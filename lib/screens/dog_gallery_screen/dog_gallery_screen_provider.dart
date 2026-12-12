import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../requests/api.dart';
import 'cubit/dog_gallery_cubit.dart';
import 'dog_gallery_screen.dart';

// Создаёт Cubit и предоставляет его экрану галереи
class DogGalleryScreenProvider extends StatelessWidget {
  const DogGalleryScreenProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DogGalleryCubit>(
      create: (context) => DogGalleryCubit(DogApi())..loadData(),
      child: const DogGalleryScreen(),
    );
  }
}
