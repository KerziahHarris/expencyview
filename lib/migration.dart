/// Save-format versions (see PLAN.md "Save format and migration").
///
/// Saves without a `schema` field are schema 1 (app 1.4.1 and earlier).
library;

import 'strings.dart';

/// The schema this app writes.
const currentSchema = 2;

/// Thrown for a save from a newer app than this one.
class NewerSchemaException implements Exception {
  NewerSchemaException(this.schema);
  final int schema;
  @override
  String toString() => L.errNewerData(schema);
}

int schemaOf(Map<String, dynamic> json) =>
    (json['schema'] as num?)?.toInt() ?? 1;

/// Returns a migrated copy of [json] at [currentSchema]. Never edits [json].
/// Throws [NewerSchemaException] for saves from a newer app.
Map<String, dynamic> migrate(Map<String, dynamic> json) {
  var schema = schemaOf(json);
  if (schema > currentSchema) throw NewerSchemaException(schema);
  var out = Map<String, dynamic>.of(json);
  while (schema < currentSchema) {
    out = switch (schema) {
      1 => _v1to2(out),
      _ => throw StateError('No migration from schema $schema'),
    };
    schema++;
  }
  out['schema'] = currentSchema;
  return out;
}

/// 1 → 2: adds the app mode and an empty business.
Map<String, dynamic> _v1to2(Map<String, dynamic> j) => {
  ...j,
  'mode': j['mode'] ?? 'personal',
  'bothView': j['bothView'] ?? 'separate',
  'ownerPayShare': j['ownerPayShare'] ?? 0,
  'business': j['business'] ?? const <String, dynamic>{},
  'schema': 2,
};
