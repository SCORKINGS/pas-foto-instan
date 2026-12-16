import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/passport_photo_model.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Contract separating UI/Controllers from REST API calls.
abstract class ApiSyncService {
  String get baseUrl;
  void updateBaseUrl(String newUrl);

  Future<bool> checkHealth();
  Future<List<PassportPhotoModel>> fetchPhotos();
  Future<PassportPhotoModel> getPhotoDetail(int id);
  Future<PassportPhotoModel> uploadPassportPhoto({
    required PassportPhotoModel photo,
    required File jpgFile,
  });
  Future<PassportPhotoModel> updatePassportPhoto({
    required int id,
    required PassportPhotoModel photo,
    File? jpgFile,
  });
  Future<void> deletePhoto(int id);
}

/// Real HTTP client communicating with the Node.js + Express + MySQL backend.
class HttpApiSyncService implements ApiSyncService {
  HttpApiSyncService({
    String baseUrl = defaultEmulatorBaseUrl,
    http.Client? client,
  }) : _baseUrl = _normalizeBaseUrl(baseUrl),
       _client = client ?? http.Client();

  static const String defaultEmulatorBaseUrl = 'http://10.0.2.2:3000';
  static const Duration _healthTimeout = Duration(seconds: 4);
  static const Duration _requestTimeout = Duration(seconds: 6);
  static const Duration _uploadTimeout = Duration(seconds: 12);

  String _baseUrl;
  final http.Client _client;

  @override
  String get baseUrl => _baseUrl;

  @override
  void updateBaseUrl(String newUrl) {
    _baseUrl = _normalizeBaseUrl(newUrl);
  }

  static String _normalizeBaseUrl(String url) {
    final trimmed = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return defaultEmulatorBaseUrl;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return 'http://$trimmed';
    }
    return trimmed;
  }

  Uri _apiUri(String path) => Uri.parse('$_baseUrl/api/v1$path');

  @override
  Future<bool> checkHealth() async {
    try {
      final response = await _client
          .get(_apiUri('/health'))
          .timeout(_healthTimeout);
      if (response.statusCode != 200) return false;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['success'] == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<PassportPhotoModel>> fetchPhotos() async {
    try {
      final response = await _client
          .get(_apiUri('/photos'))
          .timeout(_requestTimeout);
      final data = _decodeEnvelope(response);
      if (data is! List) return const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(
            (item) => PassportPhotoModel.fromApiJson(item, baseUrl: _baseUrl),
          )
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  @override
  Future<PassportPhotoModel> getPhotoDetail(int id) async {
    try {
      final response = await _client
          .get(_apiUri('/photos/$id'))
          .timeout(_requestTimeout);
      final data = _decodeEnvelope(response);
      if (data is! Map<String, dynamic>) {
        throw const ApiException('Format respons detail foto tidak valid.');
      }
      return PassportPhotoModel.fromApiJson(data, baseUrl: _baseUrl);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  @override
  Future<PassportPhotoModel> uploadPassportPhoto({
    required PassportPhotoModel photo,
    required File jpgFile,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _apiUri('/photos'));
      request.fields['background_color'] = photo.backgroundColor.code;
      request.fields['photo_size'] = photo.size.code;
      if (photo.width != null) {
        request.fields['width'] = photo.width.toString();
      }
      if (photo.height != null) {
        request.fields['height'] = photo.height.toString();
      }
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          jpgFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamed = await _client.send(request).timeout(_uploadTimeout);
      final response = await http.Response.fromStream(streamed);
      final data = _decodeEnvelope(response);
      if (data is! Map<String, dynamic>) {
        throw const ApiException('Respons upload tidak valid dari server.');
      }
      return PassportPhotoModel.fromApiJson(
        data,
        baseUrl: _baseUrl,
        localImagePath: jpgFile.path,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  @override
  Future<PassportPhotoModel> updatePassportPhoto({
    required int id,
    required PassportPhotoModel photo,
    File? jpgFile,
  }) async {
    try {
      http.Response response;
      if (jpgFile != null) {
        final request = http.MultipartRequest('PUT', _apiUri('/photos/$id'));
        request.fields['background_color'] = photo.backgroundColor.code;
        request.fields['photo_size'] = photo.size.code;
        if (photo.width != null) {
          request.fields['width'] = photo.width.toString();
        }
        if (photo.height != null) {
          request.fields['height'] = photo.height.toString();
        }
        request.files.add(
          await http.MultipartFile.fromPath(
            'photo',
            jpgFile.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
        final streamed = await _client.send(request).timeout(_uploadTimeout);
        response = await http.Response.fromStream(streamed);
      } else {
        response = await _client
            .put(
              _apiUri('/photos/$id'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'background_color': photo.backgroundColor.code,
                'photo_size': photo.size.code,
              }),
            )
            .timeout(_requestTimeout);
      }

      final data = _decodeEnvelope(response);
      if (data is! Map<String, dynamic>) {
        throw const ApiException('Respons update tidak valid dari server.');
      }
      return PassportPhotoModel.fromApiJson(
        data,
        baseUrl: _baseUrl,
        localImagePath: jpgFile?.path ?? photo.imagePath,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  @override
  Future<void> deletePhoto(int id) async {
    try {
      final response = await _client
          .delete(_apiUri('/photos/$id'))
          .timeout(_requestTimeout);
      _decodeEnvelope(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _mapNetworkError(e);
    }
  }

  dynamic _decodeEnvelope(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'Server mengembalikan respons tidak valid (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['success'] == true) {
      return body['data'];
    }

    final message =
        body['message']?.toString() ??
        'Permintaan ke server gagal (HTTP ${response.statusCode}).';
    throw ApiException(message, statusCode: response.statusCode);
  }

  ApiException _mapNetworkError(Object error) {
    final hint = _baseUrl.contains('10.0.2.2')
        ? ' (10.0.2.2 hanya untuk Android Emulator; untuk HP fisik gunakan IP LAN laptop di Profil)'
        : '';
    if (error is TimeoutException) {
      return ApiException('Koneksi ke server ($_baseUrl) habis waktu$hint.');
    }
    if (error is SocketException || error is http.ClientException) {
      return ApiException(
        'Tidak dapat terhubung ke server ($_baseUrl)$hint. Pastikan backend berjalan di port 3000 dan Firewall mengizinkan akses LAN.',
      );
    }
    return const ApiException('Terjadi gangguan saat menghubungi server API.');
  }
}
