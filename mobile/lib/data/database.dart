import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Small values such as the language and the "onboarding seen" flag.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// OH-02: which version of the terms was accepted, and when.
class Consents extends Table {
  TextColumn get termsVersion => text()();
  DateTimeColumn get acceptedAt => dateTime()();
  BoolColumn get sharePhotos => boolean()();

  /// True after the server has stored it. Guests are never sent to the server.
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {termsVersion};
}

/// Accepted leaf photos. [ownerId] is a user id, or `guest`.
class Scans extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  TextColumn get photoPath => text()();
  TextColumn get cropId => text()();
  RealColumn get confidence => real()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Settings, Consents, Scans])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'agrivision'));

  @override
  int get schemaVersion => 1;

  Future<Map<String, String>> readSettings() async => {
    for (final row in await select(settings).get()) row.key: row.value,
  };

  /// A null [value] removes the setting.
  Future<void> writeSetting(String key, String? value) async {
    if (value == null) {
      await (delete(settings)..where((s) => s.key.equals(key))).go();
    } else {
      await into(settings)
          .insertOnConflictUpdate(Setting(key: key, value: value));
    }
  }

  Future<Consent?> consentFor(String version) => (select(
    consents,
  )..where((c) => c.termsVersion.equals(version))).getSingleOrNull();

  Future<void> saveConsent(Consent consent) =>
      into(consents).insertOnConflictUpdate(consent);

  Future<void> setConsentSynced(String version, bool synced) =>
      (update(consents)..where((c) => c.termsVersion.equals(version))).write(
        ConsentsCompanion(synced: Value(synced)),
      );

  Stream<List<Scan>> watchScans(String ownerId) =>
      (select(scans)
            ..where((s) => s.ownerId.equals(ownerId))
            ..orderBy([(s) => OrderingTerm.desc(s.createdAt)]))
          .watch();

  Future<void> addScan(Scan scan) => into(scans).insert(scan);
}
