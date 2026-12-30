import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_state.dart';
import '../../core/error_text.dart';
import '../../core/providers.dart';
import '../../data/api_client.dart';
import '../../data/auth_gateway.dart';
import '../../widgets/common.dart';

/// Shared by the account screens: runs an action and keeps its error for the banner.
mixin AccountActions<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  Object? error;
  bool _entering = false;

  AuthGateway get auth => ref.read(authGatewayProvider);
  ApiClient get api => ref.read(apiProvider);
  AppStateNotifier get app => ref.read(appStateProvider.notifier);

  Widget get errorBanner => error == null
      ? const SizedBox.shrink()
      : ErrorBanner(errorText(context.t, error!));

  Future<void> run(Future<void> Function() action) async {
    setState(() => error = null);
    try {
      await action();
    } on Exception catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  /// The last step of every sign-up and log-in, after Firebase accepted the person.
  Future<void> enter({String? name}) async {
    // Android can fill in the SMS code while the person taps the button too.
    if (_entering) return;
    _entering = true;
    try {
      await (name == null ? app.openProfile() : app.register(name));
      // A guest opens these pages on top of the home screen, and there the router does not
      // close them by itself.
      if (mounted) context.go('/home');
    } on ApiFailure catch (e) {
      if (e.code != 'profile_not_found') rethrow;
      // Verified, but the app was closed before the profile was saved.
      if (mounted) context.go('/finish');
    } finally {
      _entering = false;
    }
  }
}
