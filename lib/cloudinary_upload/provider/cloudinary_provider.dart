import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/cloudinary_upload/model/cloudinary_response.dart';
import 'package:nurse_care/cloudinary_upload/service/cloudinar_service.dart';

class UploadFile {
  final bool? isLoading;
  final String? errorMessage;
  final CloudinaryResponse? responseData;
  final bool? isDeleted;
  UploadFile({
    this.errorMessage,
    this.isLoading,
    this.responseData,
    this.isDeleted,
  });
  UploadFile copyWith({
    bool? isLoading,
    String? errorMessage,
    CloudinaryResponse? responseData,
    bool? isDeleted,
  }) {
    return UploadFile(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      responseData: responseData ?? this.responseData,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}

class CloudinaryStateProvider extends StateNotifier<UploadFile> {
  final CloudinarService _service;
  CloudinaryStateProvider(this._service) : super(UploadFile());

  Future<CloudinaryResponse> uploadDocument(String filePath) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await _service.uploadFile(filePath);
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        responseData: data,
      );
      return data;
    } catch (e) {
      debugPrint('error occur on get the url$e');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<bool> deleteDocument(String filePath, String resourceType) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await _service.deleteFile(
        filePath,
        resourceType: resourceType,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        isDeleted: data,
      );
      return data;
    } catch (e) {
      debugPrint('error occur on get the url$e');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }
}

final cloudinaryProvider =
    StateNotifierProvider<CloudinaryStateProvider, UploadFile>((ref) {
      final _service = CloudinarService();
      return CloudinaryStateProvider(_service);
    });
