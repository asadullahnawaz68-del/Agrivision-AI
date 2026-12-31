import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common.dart';

/// Invites a guest to register or log in (AM-03).
class GuestBanner extends StatelessWidget {
  const GuestBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final buttons = [
      FilledButton(
        onPressed: () => context.push('/sign-up'),
        child: Text(t.createAccount, textAlign: TextAlign.center),
      ),
      OutlinedButton(
        onPressed: () => context.push('/log-in'),
        child: Text(t.logIn, textAlign: TextAlign.center),
      ),
    ];
    return Card(
      color: const Color(0xFFFFF3D3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.guestBannerTitle, style: context.text.titleMedium),
            Text(t.guestBannerText, style: context.text.bodySmall),
            const SizedBox(height: 12),
            // Large letters need the whole width.
            if (MediaQuery.textScalerOf(context).scale(10) > 12)
              Column(spacing: 8, children: buttons)
            else
              Row(
                spacing: 10,
                children: [
                  Expanded(flex: 3, child: buttons.first),
                  Expanded(flex: 2, child: buttons.last),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
