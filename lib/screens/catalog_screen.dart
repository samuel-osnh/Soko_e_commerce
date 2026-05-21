import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../models/product_model.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];

  void _onSearchChanged(String query) async {
    if (query.isEmpty) {
      setState(() { _isSearching = false; _searchResults = []; });
    } else {
      final results = await DatabaseService().searchProducts(query);
      setState(() { _isSearching = true; _searchResults = results; });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context, auth),
          Expanded(
            child: _isSearching 
              ? _buildSearchResultsGrid() 
              : _buildCategoryList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.only(top: 50, bottom: 25, left: 15, right: 15),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo, Colors.purple],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
                onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Soko Market", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                    Text(auth.currentUser?.name ?? "Invité", 
                         style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              // --- CONSUMER POUR LE BADGE DU PANIER ---
              Consumer<CartProvider>(
                builder: (context, cart, child) {
                  return _buildCartIcon(context, cart);
                },
              ),
              const SizedBox(width: 8),
              _buildProfileIcon(context, auth),
            ],
          ),
          const SizedBox(height: 20),
          _buildSearchField(),
        ],
      ),
    );
  }

  Widget _buildCartIcon(BuildContext context, CartProvider cart) {
    int total = cart.totalItemsCount;
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 28), 
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))
        ),
        if (total > 0)
          Positioned(
            right: 5, top: 5,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1)),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$total',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getAllCategories(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return ListView.builder(
          padding: const EdgeInsets.only(top: 10, bottom: 20),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) => _buildCategorySection(snapshot.data![index]),
        );
      },
    );
  }

  Widget _buildCategorySection(Map<String, dynamic> category) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getProductsByCategory(category['idCat']),
      builder: (context, prodSnapshot) {
        if (!prodSnapshot.hasData || prodSnapshot.data!.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Text(category['name'].toString().toUpperCase(), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo[900])),
            ),
            SizedBox(
              height: 250,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 15),
                itemCount: prodSnapshot.data!.length,
                itemBuilder: (context, index) {
                  final data = prodSnapshot.data![index];
                  final product = Product.fromMap(data, data['id']); 
                  return _buildProductCard(product);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
      child: Container(
        width: 160, margin: const EdgeInsets.only(right: 15, bottom: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), child: _buildImageWidget(product.imageUrl))),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text("${product.unitPrice.toStringAsFixed(0)} F", style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResultsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(15),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final data = _searchResults[index];
        final product = Product.fromMap(data, data['id']);
        return _buildProductCard(product);
      },
    );
  }

  // --- WIDGETS UTILITAIRES ---

  Widget _buildImageWidget(String? url) {
    if (url == null || url.isEmpty) return const Icon(Icons.image);
    return url.startsWith('http') ? Image.network(url, fit: BoxFit.cover) : Image.file(File(url), fit: BoxFit.cover);
  }

  Widget _buildSearchField() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]),
      child: TextField(
        controller: _searchController, onChanged: _onSearchChanged,
        decoration: InputDecoration(hintText: "Rechercher...", prefixIcon: const Icon(Icons.search, color: Colors.indigo), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 15)),
      ),
    );
  }

  Widget _buildProfileIcon(BuildContext context, AuthProvider auth) {
    return IconButton(icon: const Icon(Icons.person_outline, color: Colors.white, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => auth.isAuthenticated ? const ProfileScreen() : const LoginScreen())));
  }
}