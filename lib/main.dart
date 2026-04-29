import 'package:flutter/material.dart';
import 'package:ratnakokshi_application/Flash_Screen/SplashScreen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "Ratnakukshi App",

      theme: ThemeData(primarySwatch: Colors.red),

      home: SplashScreen(), // 👈 First screen
    );
  }
}
