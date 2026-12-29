import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/common.dart';
import 'prepare_photo.dart';

/// Opens the gallery and returns the file, or null when the user goes back.
/// Tests replace it.
final galleryProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    return file?.readAsBytes();
  },
);

String photoProblemText(AppText t, PhotoProblem problem) => switch (problem) {
  PhotoProblem.tooSmall => t.photoTooSmall,
  PhotoProblem.unsupported => t.photoUnsupported,
};

/// IC-02: choose a photo, prepare it and show the preview.
Future<void> pickFromGallery(BuildContext context, WidgetRef ref) async {
  final original = await ref.read(galleryProvider)();
  if (original == null || !context.mounted) return;
  await openPreview(context, original);
}

Future<void> openPreview(BuildContext context, Uint8List original) async {
  try {
    final photo = await preparePhoto(original);
    if (context.mounted) context.push('/preview', extra: photo);
  } on PhotoException catch (e) {
    if (context.mounted) {
      context.showMessage(photoProblemText(context.t, e.problem));
    }
  }
}
