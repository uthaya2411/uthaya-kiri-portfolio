import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Reads the normalized current URL hash fragment without leading `#`.
String readCurrentUrlFragment() {
  final raw = web.window.location.hash;
  if (raw.isEmpty) return '';
  return raw.startsWith('#') ? raw.substring(1).toLowerCase() : raw.toLowerCase();
}

/// Replaces the current URL hash fragment cleanly without adding noisy history entries.
void replaceUrlFragment(String fragment) {
  final clean = fragment.trim().toLowerCase();
  final target = clean.isEmpty
      ? '${web.window.location.pathname}${web.window.location.search}'
      : '#$clean';
  if (web.window.location.hash == target) return;
  web.window.history.replaceState(null, '', target);
}

/// Registers a callback for browser hashchange navigation and returns a disposer.
void Function() listenUrlFragmentChanges(void Function(String fragment) onChange) {
  final web.EventListener listener = ((web.Event _) {
    onChange(readCurrentUrlFragment());
  }).toJS;
  web.window.addEventListener('hashchange', listener);
  return () => web.window.removeEventListener('hashchange', listener);
}
