import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. DÉCORATION DE FOND (Formes abstraites pour le côté Pro)
          Positioned(
            top: -100,
            right: -100,
            child: _buildCircle(300, Colors.purple.withOpacity(0.5)),
          ),
          Positioned(
            top: 50,
            left: -50,
            child: _buildCircle(150, Colors.indigo.withOpacity(0.3)),
          ),

          // 2. CONTENU PRINCIPAL
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        // Bouton retour stylisé
                        GestureDetector(
                          onTap: () => Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const HomeScreen()),
                            (route) => false,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                            ),
                            child: const Icon(Icons.close, color: Colors.purple, size: 20),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          "Rejoindre l'aventure",
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Créez un compte client pour une expérience de shopping personnalisée.",
                          style: GoogleFonts.poppins(color: Colors.grey, fontSize: 15),
                        ),
                        const SizedBox(height: 40),
                        
                        // LOGO
                        Center(child: Image.asset('assets/logo.png', height: 100)),
                        const SizedBox(height: 40),

                        // FORMULAIRE
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildCustomInput(
                                controller: _firstNameController,
                                label: "Prénom",
                                icon: Icons.person_outline,
                              ),
                              const SizedBox(height: 20),
                              _buildCustomInput(
                                controller: _nameController,
                                label: "Nom",
                                icon: Icons.badge_outlined,
                              ),
                              const SizedBox(height: 20),
                              _buildCustomInput(
                                controller: _emailController,
                                label: "Email Professionnel",
                                icon: Icons.alternate_email,
                                type: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 20),
                              _buildCustomInput(
                                controller: _passwordController,
                                label: "Mot de passe",
                                icon: Icons.lock_open_rounded,
                                isPassword: true,
                              ),
                              const SizedBox(height: 20),
                              _buildCustomInput(
                                controller: _addressController,
                                label: "Adresse complète",
                                icon: Icons.location_on_outlined,
                              ),
                              const SizedBox(height: 20),
                              _buildCustomInput(
                                controller: _phoneController,
                                label: "Téléphone",
                                icon: Icons.phone_android_rounded,
                                type: TextInputType.phone,
                              ),
                              const SizedBox(height: 40),

                              // BOUTON MAGNIFIQUE
                              _buildSubmitButton(),
                              const SizedBox(height: 30),

                              // FOOTER
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Déjà un compte ? "),
                                  GestureDetector(
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
                                    child: const Text(
                                      "Se connecter",
                                      style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 50),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. Widget pour les formes en arrière-plan
  Widget _buildCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // 2. Widget pour les inputs (Style Premium)
  Widget _buildCustomInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType type = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10, bottom: 8),
          child: Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black54)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: isPassword ? _obscureText : false,
            keyboardType: type,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.purple, size: 20),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off, size: 18),
                      onPressed: () => setState(() => _obscureText = !_obscureText),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              hintText: "Saisissez votre $label",
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            ),
            validator: (value) => value!.isEmpty ? "Champ obligatoire" : null,
          ),
        ),
      ],
    );
  }

  // 3. Widget pour le bouton de soumission (Glow effect)
  Widget _buildSubmitButton() {
    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: Colors.purple))
        : GestureDetector(
            onTap: _submit,
            child: Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.indigo],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  "CRÉER MON COMPTE",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
              ),
            ),
          );
  }

  // --- LOGIQUE DE SOUMISSION ---
  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final newCustomer = Customer(
        name: _nameController.text.trim(),
        firstName: _firstNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      bool success = await authProvider.signUp(newCustomer);

      if (mounted) setState(() => _isLoading = false);

      if (success) {
        _showSuccessAnimation();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Échec de l'inscription")));
      }
    }
  }

  void _showSuccessAnimation() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.purple.withOpacity(0.9),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user, color: Colors.white, size: 100),
                const SizedBox(height: 20),
                Text("Bienvenue !", style: GoogleFonts.playfairDisplay(fontSize: 30, color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.purple),
                  child: const Text("SE CONNECTER"),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}