import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart'; // INDISPENSABLE pour vérifier le rôle
import 'login_screen.dart';
import 'signup_screen.dart';
import 'catalog_screen.dart';
import 'profile_screen.dart';
import 'admin_dashboard.dart'; // AJOUTÉ : Import du dashboard admin

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          // 1. FOND DÉGRADÉ PREMIUM
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A1B9A), Color(0xFF311B92)],
              ),
            ),
          ),
          
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(radius: 120, backgroundColor: Colors.white.withOpacity(0.05)),
          ),
          Positioned(
            bottom: 200,
            left: -30,
            child: CircleAvatar(radius: 80, backgroundColor: Colors.white.withOpacity(0.03)),
          ),

          // 2. CONTENU PRINCIPAL
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  children: [
                    // BARRE DU HAUT DYNAMIQUE
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!auth.isAuthenticated) ...[
                            _topIconButton(context, Icons.login, "Connexion", const LoginScreen()),
                            const SizedBox(width: 25),
                            _topIconButton(context, Icons.person_add_alt_1, "S'Inscrire", const SignUpScreen()),
                          ] else 
                            // --- CONDITION RÔLE ADMIN VS CLIENT ---
                            auth.currentUser is Administrator 
                              ? _topIconButton(context, Icons.admin_panel_settings, "Dashboard", const AdminDashboard())
                              : _topIconButton(context, Icons.account_circle, "Profil", const ProfileScreen()),
                        ],
                      ),
                    ),

                    const SizedBox(height: 50),

                    // LOGO & NOM "SOKO"
                    Hero(
                      tag: 'logo',
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset('assets/logo.png', height: 120),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      "SOKO",
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontSize: 50,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 6,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "L'ACHAT À PORTÉE DE MAIN",
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w300,
                      ),
                    ),

                    const SizedBox(height: 60),

                    // SECTION BADGES
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _featureBadge(Icons.verified, "Qualité", "Premium"),
                        _featureBadge(Icons.bolt, "Vitesse", "Livraison 48h"),
                        _featureBadge(Icons.lock, "Sécurité", "Paiement sûr"),
                      ],
                    ),

                    const SizedBox(height: 60),

                    // DESCRIPTION
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "Votre boutique de confiance",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            "Découvrez une sélection rigoureuse des meilleurs produits technologiques et accessoires de luxe. Nous redéfinissons le shopping en ligne.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.6),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),

          // 3. BOUTON CATALOGUE
          Positioned(
            bottom: 40,
            left: 25,
            right: 25,
            child: SizedBox(
              height: 65,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF311B92),
                  elevation: 15,
                  shadowColor: Colors.black45,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("EXPLORER LE CATALOGUE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      SizedBox(width: 15),
                      Icon(Icons.arrow_forward_rounded, size: 22),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topIconButton(BuildContext context, IconData icon, String label, Widget target) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => target)),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _featureBadge(IconData icon, String title, String sub) {
    return Column(
      children: [
        Icon(icon, color: Colors.amberAccent, size: 28),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        Text(sub, style: const TextStyle(color: Colors.white60, fontSize: 10)),
      ],
    );
  }
}