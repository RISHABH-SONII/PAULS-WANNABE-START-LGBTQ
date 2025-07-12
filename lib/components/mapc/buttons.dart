import 'package:flutter/material.dart';

Widget YRoundedButton(
    {Color color = Colors.yellow,
    Color textColor = Colors.black,
    String text = "",
    void Function()? onPressed}) {
  return ElevatedButton(
    style: ButtonStyle(
      backgroundColor: MaterialStateProperty.all<Color>(color),
      foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
      minimumSize: MaterialStateProperty.all<Size>(const Size.fromHeight(50)),
      elevation: MaterialStateProperty.all<double>(0),
      shape: MaterialStateProperty.all(const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      )),
    ),
    onPressed: onPressed,
    child: Text(
      text,
      style: TextStyle(color: textColor, fontSize: 15),
    ),
  );
}

Widget YMaterialRoundedButton(
    {Color color = Colors.yellow, textColor = Colors.black}) {
  return ElevatedButton(
    style: ButtonStyle(
      foregroundColor: MaterialStateProperty.all<Color>(Colors.lime),
      backgroundColor: MaterialStateProperty.all<Color>(color),
      shape: MaterialStateProperty.all(RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      )),
    ),
    onPressed: () async {},
    child: Text('Ajouter'),
  );
}
