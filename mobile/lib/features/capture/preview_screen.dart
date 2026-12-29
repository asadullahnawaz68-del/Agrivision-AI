import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/common.dart';

/// PID22: look at the photo, then edit it, retake it or use it (IC-01, IC-02, IC-06).
class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, required this.photo});

  final Uint8List photo;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late Uint8List _photo = widget.photo;

  Future<void> _edit() async {
    final edited = await context.push<Uint8List>('/edit-photo', extra: _photo);
    if (edited != null && mounted) setState(() => _photo = edited);
  }

  @override
  Widget build(BuildContext context) {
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
                  child: Image.memory(_photo, fit: BoxFit.contain),
                ),
              ),
              FilledButton(
                onPressed: () => context.push('/analysis', extra: _photo),
                child: Text(t.usePhoto),
              ),
              OutlinedButton.icon(
                onPressed: _edit,
                icon: const Icon(Icons.crop_rotate),
                label: Text(t.cropAndRotate),
              ),
              TextButton(onPressed: () => context.pop(), child: Text(t.retake)),
            ],
          ),
        ),
      ),
    );
  }
}
