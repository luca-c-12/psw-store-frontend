import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/widgets/dialogs/MessageDialog.dart';
import 'package:psw_frontend/model/Model.dart';


/// Tab "Accedi". Le credenziali si inseriscono sulla pagina di Keycloak, non qui:
/// l'app non vede mai la password. Al ritorno da Keycloak l'accesso lo completa il Layout.
class LogIn extends StatefulWidget {
  LogIn() : super();

  @override
  _LogInState createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  bool _isLoading = false;


  /// [registrazione] false: pagina di login; true: pagina di registrazione (alla fine si è già dentro).
  Future<void> _vaiSuKeycloak(bool registrazione) async {
    setState(() {
      _isLoading = true;
    });
    try {
      if (registrazione) {
        await Model.sharedInstance.avviaRegistrazione();
      } else {
        await Model.sharedInstance.avviaLogin();
      }
    } catch (e) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => MessageDialog(
          titleText: "Ops...",
          bodyText: "Impossibile aprire la pagina di accesso.\n$e",
        ),
      );
    } finally {
      // di norma il browser sta già lasciando l'app; si spegne comunque l'indicatore nel caso
      // l'utente torni indietro da Keycloak e il browser mostri la pagina com'era
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (_isLoading)
            Center(
              child: CircularProgressIndicator(),
            ),
          IgnorePointer(
            ignoring: _isLoading,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.fromLTRB(0, 10, 0, 12),
                      child: Text(
                        "Accedi",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 42, fontWeight: FontWeight.w300),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Text(
                        "Verrai portato sulla pagina di accesso sicura di Keycloak e poi riportato qui.",
                        textAlign: TextAlign.center,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _vaiSuKeycloak(false),
                      icon: Icon(Icons.login_rounded),
                      label: Text("Accedi con il tuo account"),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(0, 30, 0, 0),
                      child: Text("Non hai un account?"),
                    ),
                    TextButton.icon(
                      onPressed: () => _vaiSuKeycloak(true),
                      icon: Icon(Icons.person_add_alt_1_rounded),
                      label: Text("Registrati"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


}
