import 'package:flutter/material.dart';


class CircularIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double margine;   // spazio a sinistra e a destra

  const CircularIconButton({required this.icon, this.onPressed, this.margine = 50}) : super();


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margine),
      child: RawMaterialButton(
        fillColor: Theme.of(context).primaryColor,
        onPressed: onPressed,
        shape: CircleBorder(),
        elevation: 2.0,
        child: Icon(
          icon,
        ),
        padding: EdgeInsets.all(15),
      ),
    );
  }


}