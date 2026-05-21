import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/database_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF6A1B9A)),
      ),
      body: SafeArea(
        child: SingleChildScrollView( // Empêche l'erreur de bandes jaunes (Overflow)
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                "Récupération",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF311B92),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                "Entrez votre adresse email. Nous vous enverrons un lien sécurisé pour réinitialiser votre mot de passe SOKO.",
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 50),

              // Champ Email stylisé
              _buildEmailInput(),

              const SizedBox(height: 40),

              // Bouton d'action Elite
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF6A1B9A)))
                  : _buildSendButton(),

              const SizedBox(height: 30),
              
              // Petit rappel de sécurité
              Center(
                child: Text(
                  "Vérifiez vos courriers indésirables (Spams) si vous ne recevez rien.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        style: GoogleFonts.poppins(fontSize: 16),
        decoration: InputDecoration(
          labelText: "Adresse Email",
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.alternate_email_rounded, color: Color(0xFF6A1B9A)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        onPressed: _handlePasswordReset,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF311B92),
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.deepPurple.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: const Text(
          "ENVOYER LE LIEN",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
    );
  }

  // ===========================================================================
  // LOGIQUE FIREBASE (CORRIGÉE)
  // ===========================================================================
  void _handlePasswordReset() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer un email valide."), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Vérifier si l'email existe dans notre base Firestore
      bool exists = await DatabaseService().checkEmailExists(email);

      if (exists) {
        // 2. Envoyer l'email de réinitialisation (1 SEUL ARGUMENT)
        await DatabaseService().resetPassword(email);

        if (mounted) {
          _showSuccessDialog();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Cet email n'est lié à aucun compte SOKO."), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Une erreur est survenue. Réessayez plus tard.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Icon(Icons.mark_email_read_outlined, color: Colors.green, size: 60),
        content: const Text(
          "Lien envoyé ! Consultez votre boîte mail pour changer votre mot de passe.",
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // Retour au Login
              },
              child: const Text("RETOUR AU LOGIN", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}