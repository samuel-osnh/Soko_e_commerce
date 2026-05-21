import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

// Importations des options Firebase générées
import 'firebase_options.dart';

// Importations des Providers (Logique métier)
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/wishlist_provider.dart';

// Importations des Écrans
import 'screens/home_screen.dart';

void main() async {
  // 1. Indispensable pour permettre l'initialisation des services avant runApp
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialisation de Firebase avec les options de ton projet SOKO
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // Injection des dépendances au sommet de l'application
    MultiProvider(
      providers: [
        // AuthProvider est la base pour les autres
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // CartProvider dépend de AuthProvider pour le userId
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, cart) => cart!..setUserId(auth.currentUser?.id),
        ),
        
        // WishlistProvider dépend aussi de AuthProvider
        ChangeNotifierProxyProvider<AuthProvider, WishlistProvider>(
          create: (_) => WishlistProvider(),
          update: (_, auth, wishlist) {
            if (auth.currentUser != null) {
              wishlist!.loadWishlist(auth.currentUser!.id!);
            }
            return wishlist!;
          },
        ),
      ],
      child: const SokoApp(),
    ),
  );
}

class SokoApp extends StatelessWidget {
  const SokoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SOKO Elite',
      debugShowCheckedModeBanner: false,
      
      // Configuration du Thème Premium
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF311B92), // Violet profond SOKO
          primary: const Color(0xFF311B92),
        ),
        
        // Style global des boutons pour toute l'application
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF311B92),
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
          ),
        ),
        
        // Style de la barre d'application
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
      ),

      // Page de démarrage (Landing Page SOKO)
      home: const HomeScreen(),
    );
  }
}
