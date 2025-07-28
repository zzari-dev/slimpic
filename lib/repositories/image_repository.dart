import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/compression_settings.dart';
import '../services/image_service.dart';

abstract class ImageRepository {
  Future<List<File>> pickSingleImage();
  Future<List<File>> pickMultipleImages();
  Future<CompressionResult> compressImages(List<File> images, CompressionSettings settings);
}

class ImageRepositoryImpl implements ImageRepository {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<List<File>> pickSingleImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    return pickedFile != null ? [File(pickedFile.path)] : [];
  }

  @override
  Future<List<File>> pickMultipleImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    return pickedFiles.map((file) => File(file.path)).toList();
  }

  @override
  Future<CompressionResult> compressImages(List<File> images, CompressionSettings settings) async {
    return await ImageService.compressImages(images, settings);
  }
}