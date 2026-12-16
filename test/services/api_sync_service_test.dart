import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pas_foto_instan/app/data/models/passport_photo_model.dart';
import 'package:pas_foto_instan/app/data/services/api_sync_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pas_foto_api_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('checkHealth, fetchPhotos, upload, update, and delete work with API envelope', () async {
    final jpgFile = File('${tempDir.path}${Platform.pathSeparator}sample.jpg');
    await jpgFile.writeAsBytes([0xFF, 0xD8, 0xFF, 0xD9], flush: true);

    final mockClient = MockClient((request) async {
      final path = request.url.path;
      if (request.method == 'GET' && path == '/api/v1/health') {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'status': 'ok'},
          }),
          200,
        );
      }
      if (request.method == 'POST' && path == '/api/v1/photos') {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 7,
              'file_name': 'photo_1_abc.jpg',
              'file_path': 'storage/photos/photo_1_abc.jpg',
              'photo_url':
                  'http://localhost:3000/storage/photos/photo_1_abc.jpg',
              'background_color': 'red',
              'photo_size': '3x4',
              'width': 354,
              'height': 472,
              'file_size': 4,
              'created_at': '2026-12-16T10:00:00.000Z',
            },
          }),
          201,
        );
      }
      if (request.method == 'GET' && path == '/api/v1/photos') {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 7,
                'file_name': 'photo_1_abc.jpg',
                'photo_url':
                    'http://localhost:3000/storage/photos/photo_1_abc.jpg',
                'background_color': 'red',
                'photo_size': '3x4',
                'width': 354,
                'height': 472,
                'file_size': 4,
                'created_at': '2026-12-16T10:00:00.000Z',
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'PUT' && path == '/api/v1/photos/7') {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 7,
              'file_name': 'photo_1_abc.jpg',
              'photo_url':
                  'http://10.0.2.2:3000/storage/photos/photo_1_abc.jpg',
              'background_color': 'blue',
              'photo_size': '4x6',
              'width': 354,
              'height': 472,
              'file_size': 4,
            },
          }),
          200,
        );
      }
      if (request.method == 'DELETE' && path == '/api/v1/photos/7') {
        return http.Response(jsonEncode({'success': true, 'data': null}), 200);
      }
      return http.Response(
        jsonEncode({'success': false, 'message': 'Not found'}),
        404,
      );
    });

    final api = HttpApiSyncService(
      baseUrl: 'http://10.0.2.2:3000',
      client: mockClient,
    );

    expect(await api.checkHealth(), isTrue);

    final draft = PassportPhotoModel(
      id: 'local-1',
      backgroundColor: PhotoBackgroundColor.red,
      size: PassportPhotoSize.size3x4,
      sourceType: PhotoSourceType.gallery,
      createdAt: DateTime.now(),
      width: 354,
      height: 472,
    );

    final uploaded = await api.uploadPassportPhoto(
      photo: draft,
      jpgFile: jpgFile,
    );
    expect(uploaded.serverId, 7);
    expect(
      uploaded.photoUrl,
      'http://10.0.2.2:3000/storage/photos/photo_1_abc.jpg',
    );

    final list = await api.fetchPhotos();
    expect(list.length, 1);
    expect(
      list.first.photoUrl,
      'http://10.0.2.2:3000/storage/photos/photo_1_abc.jpg',
    );

    final updated = await api.updatePassportPhoto(
      id: 7,
      photo: uploaded.copyWith(
        backgroundColor: PhotoBackgroundColor.blue,
        size: PassportPhotoSize.size4x6,
      ),
    );
    expect(updated.backgroundColor, PhotoBackgroundColor.blue);
    expect(updated.size, PassportPhotoSize.size4x6);

    await api.deletePhoto(7);
  });

  test('fromApiJson rewrites stale 10.0.2.2 or old LAN host photo_url to active baseUrl', () {
    final model = PassportPhotoModel.fromApiJson({
      'id': 9,
      'file_name': 'photo_9_lan.jpg',
      'photo_url': 'http://10.0.2.2:3000/storage/photos/photo_9_lan.jpg',
      'background_color': 'white',
      'photo_size': '2x3',
      'width': 236,
      'height': 354,
      'file_size': 1234,
    }, baseUrl: 'http://10.195.230.26:3000');

    expect(
      model.photoUrl,
      'http://10.195.230.26:3000/storage/photos/photo_9_lan.jpg',
    );
  });
}
