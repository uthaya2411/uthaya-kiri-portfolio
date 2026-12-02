/// Fallback URL fragment helper for non-web / VM widget tests.
void configureWebUrlStrategy() {}

String normalizeFragment(String raw) {
  final cleaned = raw.trim().toLowerCase();
  if (cleaned.isEmpty) return '';
  return cleaned.replaceAll(RegExp(r'^[#/]+|/+$'), '');
}

String readCurrentUrlFragment() {
  return normalizeFragment(Uri.base.fragment);
}

void replaceUrlFragment(String fragment) {}

void Function() listenUrlFragmentChanges(
  void Function(String fragment) onChange,
) {
  return () {};
}
