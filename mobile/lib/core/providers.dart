import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leaf_checks/leaf_checks.dart';

import '../data/api_client.dart';
import '../data/auth_gateway.dart';
import '../data/content.dart';
import '../data/database.dart';
import '../data/token_store.dart';
import 'config.dart';

/// Everything the app talks to. Tests replace these with fakes.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Set in main.dart when Firebase is configured.
final authGatewayProvider = Provider<AuthGateway>(
  (ref) => const NoAuthGateway(),
);

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => const SecureTokenStore(),
);

final apiProvider = Provider<ApiClient>((ref) {
  final auth = ref.watch(authGatewayProvider);
  return ApiClient(baseUrl: AppConfig.apiUrl, token: auth.idToken);
});

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) =>
      ContentRepository(ref.watch(databaseProvider), ref.watch(apiProvider)),
);

/// Shows the saved crops at once and refreshes them when an update arrives.
final cropsProvider = StreamProvider<List<Crop>>((ref) async* {
  final content = ref.watch(contentRepositoryProvider);
  yield await content.crops();
  if (await content.update()) yield await content.crops();
});

/// Null while the app has no trained model.
final leafModelProvider = FutureProvider<LeafModelFile?>(
  (ref) => LeafModelFile.load(),
);
