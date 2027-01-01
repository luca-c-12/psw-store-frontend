// Funzioni che esistono solo nel browser. Sul web si usa BrowserWeb.dart; altrove (es. i test, che girano
// sulla Dart VM dove dart:js_interop non c'è) una versione che non fa nulla.
export 'BrowserStub.dart' if (dart.library.js_interop) 'BrowserWeb.dart';
