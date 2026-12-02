/// Fallback URL fragment helper for non-web / VM widget tests.
String readCurrentUrlFragment() {
  final frag = Uri.base.fragment;
  return frag.trim().toLowerCase();
}

void replaceUrlFragment(String fragment) {}

void Function() listenUrlFragmentChanges(
  void Function(String fragment) onChange,
) {
  return () {};
}
