import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/widgets/dialogs/MessageDialog.dart';
import 'package:psw_frontend/model/Model.dart';
import 'package:psw_frontend/model/support/LogInResult.dart';


/// L'account del cliente che sta accedendo è disattivato: l'accesso resta in sospeso finché l'utente
/// non sceglie se riattivarlo. Si apre al ritorno da Keycloak, dal Layout.
Future<void> proponiRiattivazione(BuildContext context) async {
  bool? riattiva = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text("Account disattivato"),
      content: Text(
        "Il tuo account è disattivato. Vuoi riattivarlo ed entrare? "
        "Ordini, recensioni e saldo sono ancora quelli di prima.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text("No"),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text("Riattiva ed entra"),
        ),
      ],
    ),
  );
  if (riattiva != true || !context.mounted) {
    await Model.sharedInstance.annullaAccessoSospeso();
    return;
  }
  LogInResult result = await Model.sharedInstance.riattivaAccount();
  if (!context.mounted) return;
  if (result != LogInResult.logged) {
    showDialog(
      context: context,
      builder: (context) => MessageDialog(
        titleText: "Ops...",
        bodyText: "Non è stato possibile riattivare l'account.\n${Model.sharedInstance.ultimoErroreLogin ?? ''}",
      ),
    );
  }
}
