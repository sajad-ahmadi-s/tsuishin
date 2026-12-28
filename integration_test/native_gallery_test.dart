import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tsuishin/features/attachments/data/attachment_picker.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('recent photos can be prepared for upload', (tester) async {
    await tester.runAsync(() async {
      final photos = await const NativeGalleryRepository().recent();
      expect(photos, isNotNull);
      expect(photos, isNotEmpty);
      for (final photo in photos!.take(2)) {
        expect(photo.thumbnail, isNotNull);
        final file = await AttachmentPicker().pickRecent(photo.id);
        expect(file, isNotNull);
        expect(file!.bytes, isNotEmpty);
      }
    });
  });
}
