/// Resolves a possibly relative media path returned by the backend.
String resolveMediaUrl(String raw, String baseUrl) {
  final value = raw.trim();
  if (value.isEmpty) {
    return '';
  }
  final uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme) {
    return value;
  }
  return '$baseUrl$value';
}
