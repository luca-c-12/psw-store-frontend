import 'package:flutter/material.dart';
import 'package:psw_frontend/UI/App.dart';
import 'package:psw_frontend/model/Model.dart';
import 'package:psw_frontend/model/support/Browser.dart';


void main() {
  // risposta di Keycloak, se si sta tornando dalla pagina di login
  Model.sharedInstance.rispostaKeycloak = prelevaParametri();
  runApp(App());
}
