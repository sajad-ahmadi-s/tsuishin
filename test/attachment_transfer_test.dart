import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tsuishin/features/attachments/data/attachment_picker.dart';
import 'package:tsuishin/features/attachments/data/attachment_image_preview.dart';
import 'package:tsuishin/features/attachments/data/attachment_transport.dart';
import 'package:tsuishin/features/attachments/data/attachment_upload_request.dart';
import 'package:tsuishin/features/attachments/logic/attachment_validation.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

void main() {
  testWidgets('picked images have a compact preview and dimensions', (
    tester,
  ) async {
    final result = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(
        const ui.Rect.fromLTWH(0, 0, 40, 60),
        ui.Paint()..color = const ui.Color(0xFFFF0000),
      );
      final image = await recorder.endRecording().toImage(40, 60);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final file = PickedAttachment(
        name: 'photo.png',
        contentType: 'image/png',
        bytes: data!.buffer.asUint8List(),
      );
      return withImagePreview(file);
    });
    expect(result!.width, 40);
    expect(result.height, 60);
    expect(result.preview, isNotEmpty);
  });
  test('gallery photos with blank or invalid titles use a safe name', () {
    final bytes = Uint8List.fromList([
      0x89,
      0x50,
      0x4e,
      0x47,
      0x0d,
      0x0a,
      0x1a,
      0x0a,
    ]);
    expect(validatedGalleryAttachment('', bytes).name, 'photo');
    expect(validatedGalleryAttachment('bad\u0000name', bytes).name, 'photo');
    expect(
      validatedGalleryAttachment('landscape.png', bytes).name,
      'landscape.png',
    );
    expect(validatedGalleryAttachment('', bytes).contentType, 'image/png');
  });
  test('picker routes each source and preserves cancellation', () async {
    final sources = <ImageSource>[];
    var fileCalls = 0;
    final picker = AttachmentPicker(
      pickImage: (source) async {
        sources.add(source);
        return XFile.fromData(
          Uint8List.fromList([1, 2, 3]),
          path: 'sample.jpg',
        );
      },
      pickFile: () async {
        fileCalls++;
        return null;
      },
    );
    expect((await picker.pick(AttachmentSource.gallery))?.name, 'sample.jpg');
    expect((await picker.pick(AttachmentSource.camera))?.name, 'sample.jpg');
    expect(await picker.pick(AttachmentSource.file), isNull);
    expect(sources, [ImageSource.gallery, ImageSource.camera]);
    expect(fileCalls, 1);
  });

  test(
    'file picker retains the provided name rather than its temporary path',
    () async {
      final picker = AttachmentPicker(
        pickFile: () async => (
          file: XFile.fromData(
            Uint8List.fromList([1, 2, 3]),
            path: 'temporary-cache',
          ),
          name: 'report.pdf',
        ),
      );
      final file = await picker.pick(AttachmentSource.file);
      expect(file?.name, 'report.pdf');
    },
  );

  test('validates picked file sizes, names, and image type', () {
    final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);
    final file = validatedAttachment('folder/photo.png', png);
    expect(file.name, 'photo.png');
    expect(file.contentType, 'image/png');
    png[0] = 0;
    expect(file.bytes.first, 137);
    expect(() => file.bytes[0] = 0, throwsUnsupportedError);
    expect(
      () => validatedAttachment('empty.txt', Uint8List(0)),
      throwsA(
        isA<AttachmentPickException>().having(
          (e) => e.reason,
          'reason',
          AttachmentPickFailure.empty,
        ),
      ),
    );
    expect(
      () => validatedAttachment('huge.bin', Uint8List(attachmentMaxBytes + 1)),
      throwsA(
        isA<AttachmentPickException>().having(
          (e) => e.reason,
          'reason',
          AttachmentPickFailure.tooLarge,
        ),
      ),
    );
    expect(
      () => validatedAttachment('bad\u0000name', Uint8List(1)),
      throwsA(
        isA<AttachmentPickException>().having(
          (e) => e.reason,
          'reason',
          AttachmentPickFailure.invalidName,
        ),
      ),
    );
  });

  test(
    'streamed upload reports progress and cancels before subsequent chunks',
    () async {
      final cancellation = AttachmentCancellation();
      final progress = <int>[];
      final request = AttachmentUploadRequest(
        'POST',
        Uri.parse('https://example.test/upload'),
        bytes: Uint8List(150000),
        cancellation: cancellation,
        onProgress: (sent, total) {
          progress.add(sent);
          cancellation.cancel();
        },
      );
      expect(request.contentLength, 150000);
      await expectLater(
        request.finalize().toBytes(),
        throwsA(
          isA<AttachmentTransferException>().having(
            (e) => e.reason,
            'reason',
            AttachmentTransferFailure.cancelled,
          ),
        ),
      );
      expect(progress, [65536]);
    },
  );
  test('authenticated upload and download preserve bytes and report progress', () async {
    const path =
        '11111111-1111-4111-8111-111111111111/22222222-2222-4222-8222-222222222222/33333333-3333-4333-8333-333333333333';
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    final client = MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer test-token');
      expect(request.headers['apikey'], 'test-key');
      expect(request.url.path, '/storage/v1/object/direct-attachments/$path');
      if (request.method == 'POST') {
        expect(request.bodyBytes, bytes);
        expect(request.headers['content-type'], 'application/octet-stream');
        return http.Response('', 200);
      }
      return http.Response.bytes(bytes, 200);
    });
    addTearDown(client.close);
    final transport = AttachmentTransport(
      Uri.parse('https://example.test/storage/v1'),
      'test-key',
      'test-token',
      client,
    );
    final uploadProgress = <int>[];
    final uploaded = await transport.upload(
      objectPath: path,
      file: PickedAttachment(
        name: 'file.bin',
        contentType: 'application/octet-stream',
        bytes: bytes,
      ),
      cancellation: AttachmentCancellation(),
      onProgress: (count, _) => uploadProgress.add(count),
    );
    expect(uploaded, isTrue);
    expect(uploadProgress.last, bytes.length);
    final downloadProgress = <int>[];
    final result = await transport.download(
      objectPath: path,
      expectedSize: bytes.length,
      cancellation: AttachmentCancellation(),
      onProgress: (count, _) => downloadProgress.add(count),
    );
    expect(result, bytes);
    expect(downloadProgress.last, bytes.length);
    await expectLater(
      transport.download(
        objectPath: path,
        expectedSize: 2,
        cancellation: AttachmentCancellation(),
        onProgress: (_, _) {},
      ),
      throwsA(
        isA<AttachmentTransferException>().having(
          (e) => e.reason,
          'reason',
          AttachmentTransferFailure.invalidResponse,
        ),
      ),
    );
  });
}
