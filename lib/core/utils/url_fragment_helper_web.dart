import 'dart:js_interop';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:web/web.dart' as web;

/// Uses path URL strategy so Flutter Web never hijacks or wipes browser `#hash` fragments.
void configureWebUrlStrategy() {
  usePathUrlStrategy();
}

String _normalizeToken(String raw) {
  var value = raw.trim().toLowerCase();
  while (value.startsWith('#') || value.startsWith('/')) {
    value = value.substring(1);
  }
  while (value.endsWith('/')) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

/// Reads the normalized current URL fragment or deep-link path without leading `#` or `/`.
String readCurrentUrlFragment() {
  final hashToken = _normalizeToken(web.window.location.hash);
  if (hashToken.isNotEmpty) return hashToken;

  final pathToken = _normalizeToken(web.window.location.pathname);
  if (pathToken.isEmpty || pathToken == 'index.html') return '';
  return pathToken;
}

/// Replaces the current URL hash fragment cleanly without adding noisy history entries.
void replaceUrlFragment(String fragment) {
  final clean = _normalizeToken(fragment);
  final search = web.window.location.search;
  final target = clean.isEmpty ? '/$search' : '/$search#$clean';
  final current = '${web.window.location.pathname}$search${web.window.location.hash}';
  if (current == target) return;
  web.window.history.replaceState(null, '', target);
}

/// Registers listeners for browser hashchange and popstate navigation.
void Function() listenUrlFragmentChanges(void Function(String fragment) onChange) {
  final web.EventListener listener = ((web.Event _) {
    onChange(readCurrentUrlFragment());
  }).toJS;
  web.window.addEventListener('hashchange', listener);
  web.window.addEventListener('popstate', listener);
  return () {
    web.window.removeEventListener('hashchange', listener);
    web.window.removeEventListener('popstate', listener);
  };
}
