import 'dart:io'; // <--- INDISPENSABLE pour File
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart'; // <--- INDISPENSABLE pour la Galerie
import '../services/database_service.dart';

class AddProductScreen extends StatefulWidget {
  final String? initialCatId; // String pour Firebase

  const AddProductScreen({super.key, this.initialCatId});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _unitController = TextEditingController(text: "1 unité");

  String? _selectedCatId; 
  File? _selectedImage; // Contiendra la photo choisie
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedCatId = widget.initialCatId;
  }

  // --- FONCTION : OUVRIR LA GALERIE ---
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery, 
      imageQuality: 70 // On réduit un peu la taille pour le Cloud
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path); // Nécessite import 'dart:io'
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Nouveau Produit SOKO", style: GoogleFonts.poppins()),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ZONE IMAGE ---
              _buildLabel("ILLUSTRATION DU PRODUIT"),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.indigo.withOpacity(0.2)),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(_selectedImage!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, size: 50, color: Colors.indigo),
                            SizedBox(height: 10),
                            Text("Ajouter une photo depuis la galerie"),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 30),
              _buildLabel("CATÉGORIE"),
              _buildCategoryDropdown(),

              const SizedBox(height: 20),
              _buildLabel("NOM DU PRODUIT"),
              _buildField(_nameController, "Ex: iPhone 15 Pro", Icons.title),

              const SizedBox(height: 20),
              _buildLabel("DESCRIPTION DÉTAILLÉE"),
              _buildField(_descController, "Détails...", Icons.description, maxLines: 3),

              const SizedBox(height: 20),
              _buildLabel("PRIX UNITAIRE (FCFA)"),
              _buildField(_priceController, "0", Icons.payments, type: TextInputType.number),

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildField(_stockController, "Stock", Icons.inventory, type: TextInputType.number)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildField(_unitController, "Unité", Icons.straighten)),
                ],
              ),

              const SizedBox(height: 40),

              // --- BOUTON DE SAUVEGARDE CLOUD ---
              _isSaving 
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                      ),
                      onPressed: _handleSave,
                      child: const Text("METTRE EN LIGNE SUR SOKO", 
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  // --- LOGIQUE DE SAUVEGARDE SUR FIREBASE ---
  void _handleSave() async {
    if (_formKey.currentState!.validate() && _selectedCatId != null && _selectedImage != null) {
      setState(() => _isSaving = true);
      
      try {
        // 1. On envoie l'image dans Firebase Storage
        String? imageUrl = await DatabaseService().uploadProductImage(_selectedImage!);

        if (imageUrl != null) {
          // 2. On enregistre les données dans Firestore avec l'URL de l'image
          await DatabaseService().insertProduct({
            'name': _nameController.text.trim(),
            'description': _descController.text.trim(),
            'unitPrice': double.parse(_priceController.text),
            'quantity_in_stock': int.parse(_stockController.text),
            'quantity_product': _unitController.text.trim(),
            'imageUrl': imageUrl, // Lien web HTTPS
            'idCat': _selectedCatId
          });
          
          if (mounted) Navigator.pop(context);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erreur technique")));
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Veuillez choisir une image !")));
    }
  }

  // Widgets répétitifs
  Widget _buildLabel(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.indigo)));

  Widget _buildField(TextEditingController c, String h, IconData i, {TextInputType type = TextInputType.text, int maxLines = 1}) {
    return TextFormField(
      controller: c, keyboardType: type, maxLines: maxLines,
      decoration: InputDecoration(hintText: h, prefixIcon: Icon(i, color: Colors.indigo), filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
      validator: (v) => v!.isEmpty ? "Obligatoire" : null,
    );
  }

  Widget _buildCategoryDropdown() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getAllCategories(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LinearProgressIndicator();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(15)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true, value: _selectedCatId, hint: const Text("Choisir catégorie"),
              items: snapshot.data!.map((cat) => DropdownMenuItem<String>(value: cat['idCat'] as String, child: Text(cat['name'].toString().toUpperCase()))).toList(),
              onChanged: (v) => setState(() => _selectedCatId = v),
            ),
          ),
        );
      },
    );
  }
}