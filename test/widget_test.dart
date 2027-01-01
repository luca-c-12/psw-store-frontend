import 'package:flutter_test/flutter_test.dart';
import 'package:psw_frontend/model/support/Formati.dart';

void main() {
  test('formattaEuro usa la virgola e due decimali', () {
    expect(formattaEuro(12.5), '€ 12,50');
  });

  test('formattaEuro separa le migliaia con il punto', () {
    expect(formattaEuro(999.99), '€ 999,99');
    expect(formattaEuro(1000), '€ 1.000,00');
    expect(formattaEuro(28999.99), '€ 28.999,99');
    expect(formattaEuro(1234567.8), '€ 1.234.567,80');
  });

  test('leggiImporto accetta sia la virgola sia il punto', () {
    expect(leggiImporto('12,50'), 12.5);
    expect(leggiImporto('12.50'), 12.5);
    expect(leggiImporto('abc'), null);
  });
}
