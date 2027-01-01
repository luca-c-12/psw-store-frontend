import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/pages/CarrelloPagina.dart';
import 'package:psw_frontend/UI/pages/DettaglioAsta.dart';
import 'package:psw_frontend/UI/pages/DettaglioProdotto.dart';
import 'package:psw_frontend/UI/pages/Storico.dart';
import 'package:psw_frontend/model/Model.dart';
import 'package:psw_frontend/model/objects/Asta.dart';
import 'package:psw_frontend/model/objects/Carrello.dart';
import 'package:psw_frontend/model/objects/Prodotto.dart';
import 'package:psw_frontend/model/support/Posizione.dart';


// Le pagine che si aprono sopra le tab. Ognuna porta con sé una descrizione (arguments) salvabile in JSON,
// che basta a riaprirla dopo un ricaricamento:
//   Navigator.of(context).push(paginaProdotto(prodotto));

MaterialPageRoute<void> _pagina(Map<String, dynamic> descrizione, Widget Function() costruisci) {
  return MaterialPageRoute(
    settings: RouteSettings(arguments: descrizione),
    builder: (context) => costruisci(),
  );
}

MaterialPageRoute<void> paginaProdotto(Prodotto prodotto) => _pagina(
  // si salvano i dati e non solo il codice: un prodotto fuori catalogo non si può rileggere dal backend
  {"pagina": "prodotto", "prodotto": prodotto.toJson()},
  () => DettaglioProdotto(prodotto: prodotto),
);

MaterialPageRoute<void> paginaAsta(Asta asta) => _pagina(
  {"pagina": "asta", "idAsta": asta.idAsta},
  () => DettaglioAsta(asta: asta),
);

MaterialPageRoute<void> paginaCarrello() => _pagina(
  {"pagina": "carrello"},
  () => Scaffold(
    appBar: AppBar(title: Text("Carrello")),
    body: CarrelloPagina(),
  ),
);

MaterialPageRoute<void> paginaStorico(int tab) => _pagina(
  {"pagina": "storico"},
  () => Storico(tabIniziale: tab),
);

MaterialPageRoute<void> paginaOrdine(int idOrdine, {bool admin = false, Ordine? ordine}) => _pagina(
  {"pagina": "ordine", "idOrdine": idOrdine, "admin": admin},
  () => RiepilogoOrdine(idOrdine: idOrdine, admin: admin, ordine: ordine),
);


/// Tiene aggiornato l'elenco delle pagine aperte (finestre di dialogo escluse).
class OsservatorePagine extends NavigatorObserver {
  final List<Route<dynamic>> _aperte = [];

  bool _descritta(Route<dynamic>? route) {
    Object? argomenti = route?.settings.arguments;
    return argomenti is Map && argomenti["pagina"] != null;
  }

  void _salva() {
    Posizione.ricorda("pagine", _aperte.map((r) => r.settings.arguments).toList());
  }

  void _chiusa(Route<dynamic> route) {
    if (_aperte.remove(route)) _salva();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!_descritta(route)) return;
    _aperte.add(route);
    _salva();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _chiusa(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _chiusa(route);
}


/// Le pagine che erano aperte prima del ricaricamento, dalla più bassa alla più alta. Ci si ferma alla prima
/// che non si può riaprire (es. sessione scaduta o asta non più disponibile).
Future<List<Route<void>>> pagineDaRiaprire() async {
  List<Route<void>> pagine = [];
  dynamic salvate = Posizione.riprendi("pagine");
  Posizione.ricorda("pagine", null);
  try {
    for (dynamic descrizione in salvate ?? []) {
      Route<void>? pagina = await _riapri(descrizione);
      if (pagina == null) break;
      pagine.add(pagina);
    }
  } catch (_) {
    // dati non più validi o backend non raggiungibile: si riaprono solo quelle trovate finora
  }
  return pagine;
}

Future<Route<void>?> _riapri(Map<String, dynamic> d) async {
  Model model = Model.sharedInstance;
  switch (d["pagina"]) {
    case "prodotto":
      return paginaProdotto(Prodotto.fromJson(d["prodotto"]));
    case "asta":
      return paginaAsta(await model.getAsta(d["idAsta"]));
    case "carrello":
      return model.admin ? null : paginaCarrello();
    case "storico":
      return model.cliente ? paginaStorico(0) : null;
    case "ordine":
      bool admin = d["admin"] == true;
      bool permesso = admin ? model.admin : model.cliente;
      return permesso ? paginaOrdine(d["idOrdine"], admin: admin) : null;
  }
  return null;
}


/// Ricorda la tab scelta nel DefaultTabController che lo contiene.
class RicordaTab extends StatefulWidget {
  final String chiave;
  final List<String>? nomi;   // se le tab cambiano con il tipo di utente si salva il nome invece della posizione
  final Widget child;

  RicordaTab({required this.chiave, this.nomi, required this.child}) : super();

  @override
  _RicordaTabState createState() => _RicordaTabState();
}

class _RicordaTabState extends State<RicordaTab> {
  TabController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    TabController nuovo = DefaultTabController.of(context);
    if (nuovo == _controller) return;
    _controller?.removeListener(_salva);
    _controller = nuovo;
    nuovo.addListener(_salva);
    _salva();
  }

  void _salva() {
    int indice = _controller!.index;
    Posizione.ricorda(widget.chiave, widget.nomi == null ? indice : widget.nomi![indice]);
  }

  @override
  void dispose() {
    _controller?.removeListener(_salva);
    // le tab interne si dimenticano quando si chiude la loro pagina; quelle principali ci sono sempre
    if (widget.nomi == null) Posizione.ricorda(widget.chiave, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
