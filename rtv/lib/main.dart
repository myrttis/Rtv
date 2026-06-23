import 'package:flutter/material.dart';
import 'pages/remote_control_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RTVApp());
}

class RTVApp extends StatelessWidget {
  const RTVApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RTV',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const RemoteControlPage(),
    );
  }
}