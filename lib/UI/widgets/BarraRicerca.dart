import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/widgets/buttons/CircularIconButton.dart';
import 'package:psw_frontend/model/objects/Prodotto.dart';

/// Barra di ricerca di Catalogo e Aste: campi di testo, menu delle categorie e bottone "cerca".
/// Su schermi larghi sta su una riga; su quelli stretti (telefono) i campi vanno sopra
/// e categoria e bottone sotto, altrimenti il menu non lascerebbe spazio ai campi.
class BarraRicerca extends StatelessWidget {
  static const double LARGHEZZA_MINIMA_RIGA_UNICA = 700;

  final List<Widget> campi;
  final String? categoria;
  final ValueChanged<String?>? onCategoria;   // null = menu disattivato
  final VoidCallback? onCerca;                // null = bottone disattivato


  const BarraRicerca({required this.campi, required this.categoria, this.onCategoria, this.onCerca}) : super();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, vincoli) {
        List<Widget> campiFlessibili = campi.map((c) => Flexible(child: c)).toList();
        if (vincoli.maxWidth >= LARGHEZZA_MINIMA_RIGA_UNICA) {
          return Row(
            children: [
              ...campiFlessibili,
              _menuCategorie(espanso: false),
              CircularIconButton(icon: Icons.search_rounded, onPressed: onCerca),
            ],
          );
        }
        return Column(
          children: [
            Row(children: campiFlessibili),
            Row(
              children: [
                SizedBox(width: 10),
                Expanded(child: _menuCategorie(espanso: true)),
                CircularIconButton(icon: Icons.search_rounded, onPressed: onCerca, margine: 5),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _menuCategorie({required bool espanso}) {
    return DropdownButton<String?>(
      value: categoria,
      isExpanded: espanso,
      hint: Text("Tutte le categorie"),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text("Tutte le categorie"),
        ),
        ...CATEGORIE.entries.map(
          (e) => DropdownMenuItem<String?>(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: onCategoria,
    );
  }


}
