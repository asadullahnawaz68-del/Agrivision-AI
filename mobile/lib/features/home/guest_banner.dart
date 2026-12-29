import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common.dart';

/// Invites a guest to register (AM-03).
class GuestBanner extends StatelessWidget {
  const GuestBanner({super.key});

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFFFFF3D3),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: const Icon(Icons.cloud_upload),
      title: Text(context.t.guestBannerTitle, style: context.text.titleMedium),
      subtitle: Text(context.t.guestBannerText),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/sign-up'),
    ),
  );
}
