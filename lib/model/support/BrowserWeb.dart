import 'dart:js_interop';

@JS('history')
external _Cronologia get _cronologia;

extension type _Cronologia._(JSObject _) implements JSObject {
  external JSAny? get state;
  external void replaceState(JSAny? stato, String titolo, String indirizzo);
}

@JS('location')
external _Indirizzo get _indirizzo;

extension type _Indirizzo._(JSObject _) implements JSObject {
  external void assign(String url);
  external void replace(String url);
}

/// Memoria della singola scheda: resta quando si ricarica la pagina, si svuota quando si chiude la scheda.
@JS('sessionStorage')
external _Archivio get _archivio;

extension type _Archivio._(JSObject _) implements JSObject {
  external String? getItem(String chiave);
  external void setItem(String chiave, String valore);
  external void removeItem(String chiave);
}

/// Legge i parametri dell'indirizzo (?code=...&state=...) e li toglie dalla barra, senza ricaricare la pagina.
/// Va chiamata prima di runApp: Flutter aggiunge subito una voce alla cronologia e, se i parametri fossero
/// ancora lì, tornerebbero visibili con il tasto Indietro.
Map<String, String> prelevaParametri() {
  Uri attuale = Uri.base;
  if (!attuale.hasQuery) return {};
  Map<String, String> parametri = attuale.queryParameters;
  _cronologia.replaceState(
      _cronologia.state, "", attuale.path + (attuale.hasFragment ? "#${attuale.fragment}" : ""));
  return parametri;
}

/// Porta il browser su un'altra pagina. [sostituisci] true: la pagina attuale non resta nella cronologia.
void vaiAllaPagina(Uri indirizzo, {bool sostituisci = false}) {
  if (sostituisci) {
    _indirizzo.replace(indirizzo.toString());
  } else {
    _indirizzo.assign(indirizzo.toString());
  }
}

/// null se la chiave non c'è o se il browser blocca lo storage.
String? leggiDallaScheda(String chiave) {
  try {
    return _archivio.getItem(chiave);
  } catch (_) {
    return null;
  }
}

/// [valore] null cancella la chiave. Restituisce false se il browser blocca lo storage.
bool salvaNellaScheda(String chiave, String? valore) {
  try {
    if (valore == null) {
      _archivio.removeItem(chiave);
    } else {
      _archivio.setItem(chiave, valore);
    }
    return true;
  } catch (_) {
    return false;
  }
}
