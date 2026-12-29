import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leaf_checks/leaf_checks.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_state.dart';
import '../../core/providers.dart';
import '../../data/database.dart';
import '../../widgets/common.dart';

typedef PhotoChecker = Future<LeafPhotoDecision> Function(Uint8List jpeg);

/// Runs Anas's leaf_checks package on the photo. Tests replace it.
final photoCheckerProvider = Provider<PhotoChecker>(
  (ref) =>
      (jpeg) async =>
          checkLeafPhoto(jpeg, await ref.read(leafModelProvider.future)),
);

/// The private folder for accepted photos. Other apps cannot read it.
final scanFolderProvider = FutureProvider<Directory>((ref) async {
  final root = await getApplicationDocumentsDirectory();
  return Directory(p.join(root.path, 'scans')).create(recursive: true);
});

/// The owner of the records on this phone.
final scanOwnerProvider = Provider<String>((ref) {
  final session = ref.watch(appStateProvider).value?.session;
  return session is SignedIn ? session.profile.id : 'guest';
});

/// PID22: look at the photo, then retake it or use it (IC-01, IC-02).
class PreviewScreen extends ConsumerWidget {
  const PreviewScreen({super.key, required this.photo});

  final Uint8List photo;

  Future<void> _use(BuildContext context, WidgetRef ref) async {
    final LeafPhotoDecision decision;
    try {
      decision = await ref.read(photoCheckerProvider)(photo);
      if (decision is LeafAccepted) await _save(ref, decision);
    } on Exception catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
      if (context.mounted) context.showMessage(context.t.errUnknown);
      return;
    }
    if (context.mounted) {
      context.pushReplacement(
        '/result',
        extra: (photo: photo, decision: decision),
      );
    }
  }

  Future<void> _save(WidgetRef ref, LeafAccepted leaf) async {
    final id = const Uuid().v4();
    final folder = await ref.read(scanFolderProvider.future);
    final file = File(p.join(folder.path, '$id.jpg'));
    await file.writeAsBytes(photo);
    await ref
        .read(databaseProvider)
        .addScan(
          Scan(
            id: id,
            ownerId: ref.read(scanOwnerProvider),
            photoPath: file.path,
            cropId: leaf.cropId,
            confidence: leaf.confidence,
            createdAt: DateTime.now(),
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.previewTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 12,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(photo, fit: BoxFit.contain),
                ),
              ),
              BusyButton(
                label: t.usePhoto,
                onPressed: () => _use(context, ref),
              ),
              OutlinedButton(
                onPressed: () => context.pop(),
                child: Text(t.retake),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
