import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/wishlist_provider.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text("Mes Favoris", 
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF6A1B9A),
      ),
      body: !auth.isAuthenticated
          ? _buildLoginMessage(context)
          : FutureBuilder<List<Map<String, dynamic>>>(
              // Utilisation du UID String de Firebase
              future: DatabaseService().getWishlist(auth.currentUser!.id!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                final products = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final data = products[index];
                    
                    // Création de l'objet produit avec les types String
                    final product = Product(
                      id: data['id'] as String,
                      name: data['name'] as String,
                      description: data['description'] as String,
                      unitPrice: (data['unitPrice'] as num).toDouble(),
                      quantityInStock: data['quantity_in_stock'] as int,
                      quantityProduct: data['quantity_product'] ?? "1 unité",
                      idCat: data['idCat'] as String,
                      imageUrl: data['imageUrl'],
                    );

                    // On passe le UID String au widget de la carte
                    return _buildFavoriteTile(context, product, wishlist, auth.currentUser!.id!);
                  },
                );
              },
            ),
    );
  }

  // --- CORRECTION DU TYPE : userId est maintenant un String ---
  Widget _buildFavoriteTile(BuildContext context, Product product, WishlistProvider wishlist, String userId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        onTap: () => Navigator.push(
          context, 
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))
        ),
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 65,
            height: 65,
            color: Colors.grey[100],
            child: (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                ? (product.imageUrl!.startsWith('http') 
                    ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                    : Image.file(File(product.imageUrl!), fit: BoxFit.cover))
                : const Icon(Icons.image, color: Colors.grey),
          ),
        ),
        title: Text(
          product.name, 
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)
        ),
        subtitle: Text(
          "${product.unitPrice.toStringAsFixed(0)} FCFA", 
          style: const TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.w600)
        ),
        trailing: IconButton(
          icon: const Icon(Icons.favorite, color: Colors.red, size: 28),
          onPressed: () => wishlist.toggleFavorite(userId, product.id!),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border_rounded, size: 100, color: Colors.grey[200]),
          const SizedBox(height: 20),
          Text(
            "Votre wishlist est vide",
            style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[400], fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          const Text("Parcourez le catalogue pour ajouter des articles.", 
            style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildLoginMessage(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline_rounded, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text("Connectez-vous pour voir vos favoris"),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("RETOUR")
          )
        ],
      ),
    );
  }
}