import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/Percorsi.dart';
import 'package:psw_frontend/UI/widgets/Avvisi.dart';
import 'package:psw_frontend/UI/widgets/Footer.dart';
import 'package:psw_frontend/UI/widgets/BarraRicerca.dart';
import 'package:psw_frontend/UI/widgets/InputField.dart';
import 'package:psw_frontend/UI/widgets/ProductCard.dart';
import 'package:psw_frontend/UI/widgets/buttons/StadiumButton.dart';
import 'package:psw_frontend/model/Model.dart';
import 'package:psw_frontend/model/objects/Pagina.dart';
import 'package:psw_frontend/model/objects/Prodotto.dart';
import 'package:psw_frontend/model/support/Posizione.dart';

class Catalogo extends StatefulWidget {
  Catalogo() : super();

  @override
  _CatalogoState createState() => _CatalogoState();
}

class _CatalogoState extends State<Catalogo> with AzioniPagina<Catalogo>{
  bool _searching = false;

  List<Prodotto> _products = [];
  int _pagina = 0; // prossima pagina da chiedere al backend
  bool _ultima = true; // true = non ci sono altre pagine
  String? _categoria;

  TextEditingController _searchFiledController = TextEditingController();
  TextEditingController _searchByBrandController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // dopo un ricaricamento della pagina si ripete l'ultima ricerca
    dynamic filtri = Posizione.riprendi("catalogo");
    if (filtri != null) {
      _searchFiledController.text = filtri["nome"] ?? "";
      _searchByBrandController.text = filtri["marca"] ?? "";
      _categoria = filtri["categoria"];
    }
    _search(daCapo: true);
  }

  @override
  void dispose() {
    Posizione.ricorda("catalogo", null);
    _searchFiledController.dispose();
    _searchByBrandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          top(),
          Expanded(child: bottom()),
        ],
      ),
    );
  }

  Widget top() {
    return Padding(
      padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: BarraRicerca(
        campi: [
          InputField(
            labelText: "Cerca per nome",
            controller: _searchFiledController,
            onSubmit: (value) {
              _search(daCapo: true);
            },
          ),
          InputField(
            labelText: "Marca",
            controller: _searchByBrandController,
            onSubmit: (value) {
              _search(daCapo: true);
            }
          ),
        ],
        categoria: _categoria,
        onCategoria: _searching
            ? null
            : (valore) {
                setState(() {
                  _categoria = valore;
                });
                _search(daCapo: true);
              },
        onCerca: _searching
            ? null
            : () {
                _search(daCapo: true);
              },
      ),
    );
  }

  Widget bottom() {
    if (_products.isEmpty) {
      return _searching
          ? Center(child: CircularProgressIndicator())
          : noResults();
    }
    return yesResults();
  }

  Widget noResults() {
    return Center(child: Text("Nessun prodotto trovato!"));
  }

  // griglia, "Carica altri" e footer scorrono insieme, come in una pagina web
  Widget yesResults() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(12),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              childAspectRatio: 0.68,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ProductCard(
                  product: _products[index],
                  onTap: () {
                    Navigator.of(context).push(paginaProdotto(_products[index]));
                  },
                );
              },
              childCount: _products.length,
            ),
          ),
        ),
        if (!_ultima)
          SliverToBoxAdapter(
            child: Center(
              child: StadiumButton(
                title: "Carica altri",
                icon: Icons.expand_more_rounded,
                disabled: _searching,
                onPressed: () {
                  _search(daCapo: false);
                },
              ),
            ),
          ),
        SliverToBoxAdapter(child: Footer()),
      ],
    );
  }

  /// Carica una pagina di prodotti e la aggiunge alla griglia.
  ///   daCapo = true  → nuova ricerca (riparte dalla prima pagina)
  ///   daCapo = false → "Carica altri" (pagina successiva)
  Future<void> _search({bool daCapo = true}) async {
    if (_searching) return;
    if (daCapo) {
      Posizione.ricorda("catalogo", {
        "nome": _searchFiledController.text,
        "marca": _searchByBrandController.text,
        "categoria": _categoria,
      });
      setState(() {
        _pagina = 0;
        _products.clear();
        _ultima = true;
      });
    }
    await esegui(() async {
      Pagina<Prodotto> p = await Model.sharedInstance.cercaProdotti(
        _searchFiledController.text,
        _categoria,
        _searchByBrandController.text,
        _pagina,
      );
      if (!mounted) return;
      setState(() {
        _products.addAll(p.contenuto);
        _ultima = p.ultima;
        _pagina++;
      });
    }, imposta: (v) => _searching = v);
  }
}
