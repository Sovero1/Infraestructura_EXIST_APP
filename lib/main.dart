import 'package:app_alc/pages/alcantarilla_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Niveles de Servicio',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: AlcantarillaPage(), // Pagina principal
      
    );
  }
}
