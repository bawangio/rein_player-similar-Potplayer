String redactNavigatorPreviewUri(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null || uri.scheme.isEmpty || uri.host.isEmpty) return value;
  var redacted = uri.replace(userInfo: '', query: '', fragment: '').toString();
  if (redacted.endsWith('#')) {
    redacted = redacted.substring(0, redacted.length - 1);
  }
  if (redacted.endsWith('?')) {
    redacted = redacted.substring(0, redacted.length - 1);
  }
  return redacted;
}
