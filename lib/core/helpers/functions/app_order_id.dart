/// Keep the external order reference separate from Sales Order and API IDs.
/// Accept numeric IDs without losing leading zeros or prefixes in string IDs.
String? normalizeAppOrderId(Object? value) {
  if (value is! String && value is! num) return null;
  if (value is num && !value.isFinite) return null;

  final text = value.toString().trim();
  return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
}
