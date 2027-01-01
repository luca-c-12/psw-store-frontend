import 'dart:convert';
import 'package:psw_frontend/model/support/Browser.dart';


/// Ricorda dove si trova l'utente (tab, pagine aperte, filtri), così dopo un ricaricamento o un passaggio
/// da Keycloak si torna nello stesso punto. Vale per la singola scheda del browser.
class Posizione {
  static const String _CHIAVE = "posizione";

  static final Map<String, dynamic> _attuale = _leggi();
  // com'era all'avvio dell'app: ogni valore si usa una volta sola, poi vale il comportamento normale
  static final Map<String, dynamic> _daRiaprire = Map.of(_attuale);


  static Map<String, dynamic> _leggi() {
    try {
      return jsonDecode(leggiDallaScheda(_CHIAVE) ?? "{}");
    } catch (_) {
      return {};
    }
  }

  /// Il valore da ripristinare dopo il ricaricamento, solo la prima volta che lo si chiede. Poi null.
  static dynamic riprendi(String chiave) => _daRiaprire.remove(chiave);

  /// [valore] null dimentica la chiave.
  static void ricorda(String chiave, dynamic valore) {
    if (valore == null) {
      _attuale.remove(chiave);
    } else {
      _attuale[chiave] = valore;
    }
    salvaNellaScheda(_CHIAVE, jsonEncode(_attuale));
  }


}
