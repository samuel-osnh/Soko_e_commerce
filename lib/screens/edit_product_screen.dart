import 'dart:io'; // Utilisé pour l'aperçu de l'image
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Utilisé pour le style pro
import 'package:image_picker/image_picker.dart'; // Pour changer la photo
import '../models/product_model.dart';
import '../services/database_service.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _descController;
  
  File? _newImage; // Pour stocker la nouvelle image si elle est changée
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.unitPrice.toString());
    _stockController = TextEditingController(text: widget.product.quantityInStock.toString());
    _descController = TextEditingController(text: widget.product.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // Fonction pour changer l'image (Galerie)
  Future<void> _changeImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _newImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // HEADER DESIGN (Indigo Gradient)
          Container(
            padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.indigo, Colors.blueAccent]),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  "Modifier Article",
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ZONE ÉDITION IMAGE
                  Center(
                    child: GestureDetector(
                      onTap: _changeImage,
                      child: Stack(
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.indigo.withOpacity(0.2)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: _newImage != null 
                                  ? Image.file(_newImage!, fit: BoxFit.cover)
                                  : (widget.product.imageUrl != null && widget.product.imageUrl!.isNotEmpty)
                                      ? Image.file(File(widget.product.imageUrl!), fit: BoxFit.cover)
                                      : const Icon(Icons.image, size: 50, color: Colors.grey),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: CircleAvatar(
                              backgroundColor: Colors.indigo,
                              radius: 18,
                              child: const Icon(Icons.edit, size: 18, color: Colors.white),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  _label("NOM DU PRODUIT"),
                  _buildField(_nameController, Icons.title),

                  const SizedBox(height: 20),
                  _label("DESCRIPTION"),
                  _buildField(_descController, Icons.description, maxLines: 3),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label("PRIX (F)"),
                            _buildField(_priceController, Icons.payments, type: TextInputType.number),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label("STOCK"),
                            _buildField(_stockController, Icons.inventory, type: TextInputType.number),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 50),

                  // BOUTON DE MISE À JOUR
                  _isSaving 
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                          ),
                          onPressed: _updateProduct,
                          child: Text("METTRE À JOUR SOKO", 
                                     style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 5),
    child: Text(text, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo)),
  );

  Widget _buildField(TextEditingController controller, IconData icon, {TextInputType type = TextInputType.text, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.indigo, size: 20),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  void _updateProduct() async {
    setState(() => _isSaving = true);
      try {
        // 1. On prépare les données (sans l'ID à l'intérieur du Map)
        Map<String, dynamic> data = {
          'name': _nameController.text.trim(),
          'description': _descController.text.trim(),
          'unitPrice': double.parse(_priceController.text),
          'quantity_in_stock': int.parse(_stockController.text),
          'imageUrl': _newImage != null ? _newImage!.path : widget.product.imageUrl,
        };

        // 2. On appelle la méthode avec les DEUX arguments : ID + DATA
        // widget.product.id est maintenant une String grâce à notre migration
        await DatabaseService().updateProduct(widget.product.id!, data);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Produit SOKO mis à jour !"), backgroundColor: Colors.green)
          );
          Navigator.pop(context);
        }
      } catch (e) {
        debugPrint("Erreur Update: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de la mise à jour"), backgroundColor: Colors.red)
        );
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
  }
}