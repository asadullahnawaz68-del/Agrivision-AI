import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:agrivision/core/validators.dart';
import 'package:agrivision/data/api_client.dart';
import 'package:agrivision/data/content.dart';
import 'package:agrivision/data/database.dart';
import 'package:agrivision/features/capture/prepare_photo.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;

void main() {
  group('texts', () {
    test('every English text has an Urdu text (LV-01)', () {
      Map<String, dynamic> read(String language) =>
          jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
              as Map<String, dynamic>;
      final english = read('en').keys.where((k) => !k.startsWith('@'));
      final urdu = read('ur');
      for (final key in english) {
        expect(urdu[key], isNotEmpty, reason: key);
        if (key == 'appName') continue;
        expect(urdu[key], matches(RegExp('[\u0600-\u06ff]')), reason: key);
      }
    });
  });

  group('input', () {
    test('Pakistani mobile numbers in every usual form', () {
      for (final input in [
        '3001234567',
        '0300 1234567',
        '0300-1234567',
        '+92 300 1234567',
        '00923001234567',
        '۰۳۰۰۱۲۳۴۵۶۷',
      ]) {
        expect(toPakistaniMobile(input), '+923001234567', reason: input);
      }
      for (final input in ['', '12', '042 1234567', '+1 300 1234567']) {
        expect(toPakistaniMobile(input), isNull, reason: input);
      }
    });

    test('SMS code, email and password', () {
      expect(toSmsCode('123 456'), '123456');
      expect(toSmsCode('۱۲۳۴۵۶'), '123456');
      expect(toSmsCode('12345'), isNull);
      expect(isEmail('ali@agrivision.pk'), isTrue);
      expect(isEmail('ali@agrivision'), isFalse);
      expect(isGoodPassword('Agri#2026'), isTrue);
      expect(isGoodPassword('12345678'), isFalse);
    });
  });

  group('preparePhoto', () {
    img.Image plain(int width, int height, {int channels = 3}) =>
        img.Image(width: width, height: height, numChannels: channels);

    test('TID11: a large photo is resized and a PNG is accepted', () async {
      final large = await preparePhoto(img.encodeJpg(plain(4000, 3000)));
      final result = img.decodeJpg(large)!;
      expect((result.width, result.height), (1600, 1200));
      final png = img.decodeJpg(
        preparePhotoSync(img.encodePng(plain(1024, 768, channels: 4))),
      )!;
      expect((png.width, png.height), (1024, 768));
    });

    test('small, damaged and other files are refused', () {
      Matcher throwsProblem(PhotoProblem problem) => throwsA(
        isA<PhotoException>().having((e) => e.problem, 'problem', problem),
      );
      final small = img.encodeJpg(plain(120, 90));
      final gif = img.encodeGif(plain(800, 800));
      final whole = img.encodePng(plain(800, 800));
      final damaged = Uint8List.sublistView(whole, 0, whole.length ~/ 2);
      final text = utf8.encode('not a photo');
      expect(
        () => preparePhotoSync(small),
        throwsProblem(PhotoProblem.tooSmall),
      );
      for (final file in [gif, damaged, text, Uint8List(0)]) {
        expect(
          () => preparePhotoSync(file),
          throwsProblem(PhotoProblem.unsupported),
        );
      }
    });

    test('NFR-05: GPS and phone details are removed, rotation is kept', () {
      final photo = plain(800, 600);
      photo.exif.imageIfd
        ..orientation = 6
        ..model = 'Test Phone';
      photo.exif.gpsIfd.setGpsLocation(latitude: 31.5, longitude: 74.3);
      final original = img.encodeJpg(photo);
      expect(latin1.decode(original), contains('Test Phone'));

      final clean = preparePhotoSync(original);
      expect(latin1.decode(clean), isNot(contains('Test Phone')));
      expect(latin1.decode(clean), isNot(contains('Exif')));
      final result = img.decodeJpg(clean)!;
      expect((result.width, result.height), (600, 800));
    });
  });

  group('ApiClient', () {
    ApiClient api(MockClientHandler handler, {String? token}) => ApiClient(
      baseUrl: 'https://api.test',
      token: () async => token,
      client: MockClient(handler),
      timeout: const Duration(milliseconds: 50),
    );
    Matcher fails(String code) =>
        throwsA(isA<ApiFailure>().having((e) => e.code, 'code', code));

    test('sends the token and reads Urdu names', () async {
      final client = api((request) async {
        expect(request.headers['Authorization'], 'Bearer abc');
        return http.Response.bytes(
          utf8.encode('{"user_id":"1","name":"علی","phone":"+92300"}'),
          200,
        );
      }, token: 'abc');
      expect((await client.me()).name, 'علی');
    });

    test('server errors, bad answers and slow connections', () async {
      await expectLater(
        api(
          (_) async => http.Response('{"error":{"code":"access_denied"}}', 403),
        ).me(),
        fails('access_denied'),
      );
      await expectLater(
        api((_) async => http.Response('<html>', 502)).me(),
        fails('unexpected'),
      );
      await expectLater(
        api((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('{}', 200);
        }).me(),
        fails('network'),
      );
    });
  });

  test('KB-05: a content update replaces the bundled crops', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    const update =
        '{"version":3,"crops":[{"crop_id":"wheat","name_en":"Wheat",'
        '"name_ur":"x","phase":1,"active":true}],"diseases":[],"sources":[]}';
    final content = ContentRepository(
      db,
      ApiClient(
        baseUrl: 'https://api.test',
        token: () async => null,
        client: MockClient(
          (request) async => request.url.path.endsWith('version')
              ? http.Response('{"version":3}', 200)
              : http.Response(update, 200),
        ),
      ),
    );
    expect((await content.load()).crops, hasLength(5));
    expect(await content.update(), isTrue);
    expect((await content.load()).crops, hasLength(1));
    expect(await content.update(), isFalse, reason: 'already up to date');
  });
}
