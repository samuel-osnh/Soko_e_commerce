import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import 'order_history_screen.dart';
import 'wishlist_screen.dart'; // Import des favoris
import 'home_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    // Sécurité : on initialise seulement si c'est un client
    if (auth.currentUser is Customer) {
      final user = auth.currentUser as Customer;
      _addressController = TextEditingController(text: user.address);
      _phoneController = TextEditingController(text: user.phone);
    } else {
      _addressController = TextEditingController();
      _phoneController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    
    // Si l'utilisateur n'est pas un client (cas rare), on affiche un message
    if (auth.currentUser is! Customer) {
      return const Scaffold(body: Center(child: Text("Accès réservé aux clients")));
    }

    final user = auth.currentUser as Customer;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Column(
        children: [
          // --- HEADER PROFILE ELITE ---
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A1B9A), Color(0xFF311B92)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    const CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person_rounded, size: 60, color: Colors.white),
                    ),
                    if (_isEditing)
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.amber,
                        child: Icon(Icons.camera_alt, size: 18, color: Colors.black),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "${user.firstName} ${user.name}".toUpperCase(),
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  user.email,
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              children: [
                // --- SECTION ACTIONS RAPIDES ---
                Text("VOTRE ACTIVITÉ", 
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 15),
                
                _buildActionCard(
                  icon: Icons.receipt_long_rounded,
                  title: "Mes Commandes",
                  subtitle: "Historique et suivi des livraisons",
                  color: Colors.blue,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
                ),
                
                const SizedBox(height: 12),

                _buildActionCard(
                  icon: Icons.favorite_rounded,
                  title: "Ma Wishlist",
                  subtitle: "Vos articles préférés sauvegardés",
                  color: Colors.redAccent,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen())),
                ),

                const SizedBox(height: 30),

                // --- SECTION INFORMATIONS (EDITABLE) ---
                _buildEditableSection(user),

                const SizedBox(height: 40),

                // --- BOUTON DECONNEXION ---
                _buildLogoutButton(context, auth),
                const SizedBox(height: 20),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEditableSection(Customer user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("COORDONNÉES", 
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF311B92))),
              IconButton(
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.edit_note_rounded, 
                     color: _isEditing ? Colors.green : Colors.grey, size: 28),
                onPressed: () async {
                  if (_isEditing) {
                    await DatabaseService().updateCustomerProfile(
                      user.id!, user.name, user.firstName, 
                      _addressController.text, _phoneController.text
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Profil SOKO mis à jour !"), backgroundColor: Colors.green));
                    }
                  }
                  setState(() => _isEditing = !_isEditing);
                },
              )
            ],
          ),
          const Divider(),
          _buildInfoTile(Icons.location_on_outlined, "Adresse de livraison", _addressController, _isEditing),
          const SizedBox(height: 10),
          _buildInfoTile(Icons.phone_iphone_rounded, "Numéro de contact", _phoneController, _isEditing),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, TextEditingController controller, bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        enabled: enabled,
        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20, color: Colors.indigo),
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
          disabledBorder: InputBorder.none,
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.indigo.withOpacity(0.2))),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.indigo)),
        ),
      ),
    );
  }

  Widget _buildActionCard({required IconData icon, required String title, required String subtitle, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider auth) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.redAccent,
          elevation: 0,
          side: const BorderSide(color: Color(0xFFFFEBEE)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: () {
          auth.logout();
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false);
        },
        icon: const Icon(Icons.power_settings_new_rounded),
        label: Text("DÉCONNEXION", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ),
    );
  }
}