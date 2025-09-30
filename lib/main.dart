// main.dart
import 'screens/main_app_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'database_helper.dart'; 

void main() async { 
  WidgetsFlutterBinding.ensureInitialized(); 
  
  
  final dbHelper = DatabaseHelper();
  await dbHelper.database; 
  print("Veritabanı bağlantısı ve potansiyel örnek veri ekleme tamamlandı."); 

  runApp(const MyApp()); 
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fidify Müzik',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.purple,
      ),
      debugShowCheckedModeBanner: false,
      home: const FidifySplashScreen(), 
    );
  }
}

class FidifySplashScreen extends StatelessWidget {
  const FidifySplashScreen({super.key});
  
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Center(
              child: Text(
                'Fidify',
                textAlign: TextAlign.center,
                style: GoogleFonts.lobster(
                  fontSize: 80,
                  fontWeight: FontWeight.bold,
                  color: Colors.purpleAccent[100],
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.purple[700]!,
                      offset: const Offset(2.0, 2.0),
                    ),
                    Shadow(
                      blurRadius: 20.0,
                      color: Colors.pinkAccent[100]!,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 50.0),
                child: Text(
                  'Uygulamaya Hoş Geldiniz!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 120.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                   backgroundColor: Colors.purpleAccent[100]?.withAlpha((255 * 0.85).round()),
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    elevation: 5,
                    textStyle: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w600
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const MainAppScreen()),
                    );
                  },
                  child: const Text('Keşfetmeye Başla'),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}