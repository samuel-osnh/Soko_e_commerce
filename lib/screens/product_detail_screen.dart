import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
// import '../models/cart_item.dart';
import '../providers/wishlist_provider.dart';
import 'login_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return const Icon(Icons.image, size: 100, color: Colors.grey);
    }

    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 100),
      );
    } else {
      return Image.file(
        File(imagePath),
        fit: BoxFit.contain,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 100),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // On écoute le CartProvider pour réagir quand l'item est ajouté
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Consumer<WishlistProvider>(
            builder: (context, wishlist, child) {
              bool isFav = wishlist.isFavorite(widget.product.id!);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.black,
                ),
                onPressed: () {
                  if (auth.isAuthenticated) {
                    wishlist.toggleFavorite(auth.currentUser!.id!, widget.product.id!);
                  } else {
                    _showLoginDialog(context);
                  }
                },
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'prod-${widget.product.id}',
              child: Container(
                height: 350,
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey[50]),
                padding: const EdgeInsets.all(20),
                child: _buildImage(widget.product.imageUrl),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name, 
                    style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  
                  Text(
                    "${widget.product.unitPrice.toStringAsFixed(0)} FCFA", 
                    style: GoogleFonts.poppins(
                      fontSize: 24, 
                      color: Colors.purple, 
                      fontWeight: FontWeight.bold
                    )
                  ),
                  
                  const SizedBox(height: 25),
                  const Divider(),
                  const SizedBox(height: 15),
                  
                  Text(
                    "Description du produit", 
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 17)
                  ),
                  const SizedBox(height: 8),
                  
                  Text(
                    "Conditionnement : ${widget.product.quantityProduct}", 
                    style: const TextStyle(color: Colors.grey, fontSize: 14)
                  ),
                  const SizedBox(height: 15),
                  
                  Text(
                    widget.product.description, 
                    style: GoogleFonts.roboto(
                      color: Colors.black87, 
                      height: 1.6, 
                      fontSize: 16
                    ),
                  ),
                  
                  const SizedBox(height: 35),
                  
                  _buildInfoRow(Icons.inventory_2_outlined, "Stock disponible", "${widget.product.quantityInStock} unités"),
                  _buildInfoRow(Icons.local_shipping_outlined, "Livraison estimée", "Rapide en 24h - 48h"),
                  _buildInfoRow(Icons.verified_user_outlined, "Garantie", "Authenticité vérifiée"),
                ],
              ),
            ),
            const SizedBox(height: 100), 
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomAction(context, cart, auth),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.purple, size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(val, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context, CartProvider cart, AuthProvider auth) {
    bool out = widget.product.quantityInStock <= 0;
    bool isInCart = cart.items.containsKey(widget.product.id);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, 
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))]
      ),
      child: out 
        ? _buildDisabledButton()
        : !isInCart 
          ? _buildAddButton(context, cart, auth)
          : _buildQuantitySelector(cart),
    );
  }

  Widget _buildDisabledButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 65),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      onPressed: null,
      child: const Text("PRODUIT INDISPONIBLE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildAddButton(BuildContext context, CartProvider cart, AuthProvider auth) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 65),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      onPressed: () {
        if (!auth.isAuthenticated) {
          _showLoginDialog(context);
        } else {
          cart.addProduct(widget.product, quantity: 1);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${widget.product.name} ajouté au panier !"),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.green,
            )
          );
        }
      },
      child: const Text("AJOUTER AU PANIER", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildQuantitySelector(CartProvider cart) {
    int currentQty = cart.items[widget.product.id]!.quantity;
    
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 65,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quantityButton(Icons.remove, () {
                  cart.updateQuantity(widget.product.id!, currentQty - 1);
                }),
                Text(
                  currentQty.toString(),
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.purple),
                ),
                _quantityButton(Icons.add, () {
                  if (currentQty < widget.product.quantityInStock) {
                    cart.updateQuantity(widget.product.id!, currentQty + 1);
                  }
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _quantityButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: Colors.purple, size: 28),
      onPressed: onPressed,
    );
  }

  void _showLoginDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Connexion requise"),
        content: const Text("Veuillez vous connecter pour ajouter des articles à votre panier."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            }, 
            child: const Text("Se connecter")
          ),
        ],
      ),
    );
  }
}