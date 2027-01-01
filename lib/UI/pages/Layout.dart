import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/Percorsi.dart';
import 'package:psw_frontend/UI/pages/Admin.dart';
import 'package:psw_frontend/UI/pages/Aste.dart';
import 'package:psw_frontend/UI/pages/CarrelloPagina.dart';
import 'package:psw_frontend/UI/pages/Catalogo.dart';
import 'package:psw_frontend/UI/pages/LogIn.dart';
import 'package:psw_frontend/UI/pages/Profilo.dart';
import 'package:psw_frontend/UI/widgets/Riattivazione.dart';
import 'package:psw_frontend/UI/widgets/dialogs/MessageDialog.dart';
import 'package:psw_frontend/model/Model.dart';
import 'package:psw_frontend/model/support/Constants.dart';
import 'package:psw_frontend/model/support/LogInResult.dart';
import 'package:psw_frontend/model/support/Posizione.dart';


class Layout extends StatefulWidget {
  final String title;


  Layout({required this.title}) : super();

  @override
  _LayoutState createState() => _LayoutState(title);
}

class _LayoutState extends State<Layout> {
  late String title;
  bool _pronto = false;       // false finché non si sa se l'utente è dentro
  String? _tabDaRiaprire;     // la tab in cui si era prima del ricaricamento

  @override
  void initState() {
    super.initState();
    _avvia();
  }

  /// Accesso (ritorno da Keycloak o ripresa della sessione), poi si riaprono la tab e le pagine di prima.
  Future<void> _avvia() async {
    var (:esito, :inUscita) = await Model.sharedInstance.avvia();
    if (inUscita) return;
    List<Route<void>> pagine = await pagineDaRiaprire();
    if (!mounted) return;
    setState(() {
      _tabDaRiaprire = Posizione.riprendi("tab");
      _pronto = true;
    });
    for (Route<void> pagina in pagine) {
      Navigator.of(context).push(pagina);
    }
    if (esito == LogInResult.account_disattivato) {
      await proponiRiattivazione(context);
    } else if (esito == LogInResult.error_unknown) {
      showDialog(
        context: context,
        builder: (context) => MessageDialog(
          titleText: "Accesso non riuscito",
          bodyText: Model.sharedInstance.ultimoErroreLogin ?? "Errore sconosciuto.",
        ),
      );
    }
  }

  /// Posizione della tab da riaprire, una volta sola. Se non c'è più (sessione scaduta) si va su "Accedi" per
  /// chi era nel profilo o nell'area admin, altrimenti sul catalogo.
  int _tabIniziale(List<String> nomi) {
    String? nome = _tabDaRiaprire;
    _tabDaRiaprire = null;
    if (!nomi.contains(nome) && (nome == "Profilo" || nome == "Admin")) nome = "Accedi";
    return nome != null && nomi.contains(nome) ? nomi.indexOf(nome) : 0;
  }


  _LayoutState(this.title);


  @override
  Widget build(BuildContext context) {
    // le tab dipendono da chi è collegato:
    //   ospite: Catalogo | Aste | (Carrello) | Accedi    cliente: Catalogo | Aste | Carrello | Profilo
    //   admin:  Catalogo | Aste | Admin
    if (!_pronto) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return ListenableBuilder(
      listenable: Model.sharedInstance,
      builder: (context, _) {
        Model model = Model.sharedInstance;
        List<Tab> tabs = [
          Tab(text: "Catalogo", icon: Icon(Icons.storefront_rounded)),
          Tab(text: "Aste", icon: Icon(Icons.gavel_rounded)),
        ];
        List<Widget> pagine = [
          Catalogo(),
          Aste(),
        ];
        if (model.cliente || (!model.loggato && Constants.CARRELLO_OSPITE)) {
          tabs.add(Tab(
            text: "Carrello",
            icon: Badge(
              isLabelVisible: model.articoliNelCarrello > 0,
              label: Text("${model.articoliNelCarrello}"),
              child: Icon(Icons.shopping_cart_rounded),
            ),
          ));
          pagine.add(CarrelloPagina());
        }
        if (model.cliente) {
          tabs.add(Tab(text: "Profilo", icon: Icon(Icons.person_rounded)));
          pagine.add(Profilo());
        }
        else if (model.admin) {
          tabs.add(Tab(text: "Admin", icon: Icon(Icons.admin_panel_settings_rounded)));
          pagine.add(Admin());
        }
        else if (!model.loggato) {
          tabs.add(Tab(text: "Accedi", icon: Icon(Icons.login_rounded)));
          pagine.add(LogIn());
        }
        List<String> nomi = tabs.map((t) => t.text!).toList();
        return DefaultTabController(
          // cambia con il tipo di utente: le tab ripartono dalla prima
          key: ValueKey("${model.loggato}-${model.admin}"),
          length: tabs.length,
          initialIndex: _tabIniziale(nomi),
          child: RicordaTab(
            chiave: "tab",
            nomi: nomi,
            child: Scaffold(
            appBar: AppBar(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              title: Row(
                children: [
                  Icon(Icons.shopping_bag_rounded),
                  SizedBox(width: 10),
                  Text(title),
                ],
              ),
              actions: [
                // riattivazione dell'account in corso
                if (model.accessoInCorso)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                if (model.loggato) ...[
                  Center(child: Text("Ciao, ${model.nomeUtente ?? ''}")),
                  IconButton(
                    tooltip: "Esci",
                    icon: Icon(Icons.logout_rounded),
                    onPressed: () {
                      model.logOut();
                    },
                  ),
                ],
                SizedBox(width: 12),
              ],
              bottom: TabBar(
                tabs: tabs,
              ),
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1200),
                child: TabBarView(
                  children: pagine,
                ),
              ),
            ),
          ),
          ),
        );
      },
    );
  }


}
