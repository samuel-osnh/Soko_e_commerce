import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// Tes imports
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../models/product_model.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';
import 'home_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  // Liste des 5 onglets de l'administration
  final List<Widget> _tabs = [
    const AdminStatsTab(),
    const AdminCategoryTab(),
    const AdminInventoryTab(),
    const AdminDeliveryTab(),
    const AdminUsersTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Column(
        children: [
          // ==========================================
          // HEADER PREMIUM SOKO
          // ==========================================
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 30, left: 25, right: 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Console SOKO",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "ADMINISTRATION ELITE",
                      style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 2),
                    ),
                  ],
                ),
                // Bouton Quitter / Logout
                GestureDetector(
                  onTap: () {
                    authProvider.logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.power_settings_new_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // ==========================================
          // CONTENU DE L'ONGLET ACTIF
          // ==========================================
          Expanded(child: _tabs[_currentIndex]),
        ],
      ),

      // ==========================================
      // BARRE DE NAVIGATION FLOTTANTE
      // ==========================================
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            selectedItemColor: const Color(0xFF1A237E),
            unselectedItemColor: Colors.grey[400],
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.analytics_rounded), label: "Stats"),
              BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: "Categories"),
              BottomNavigationBarItem(icon: Icon(Icons.inventory_2_rounded), label: "Stock"),
              BottomNavigationBarItem(icon: Icon(Icons.local_shipping_rounded), label: "Colis"),
              BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: "Comptes"),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 1. ONGLET : STATISTIQUES (Analytics)
// =============================================================================
class AdminStatsTab extends StatelessWidget {
  const AdminStatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: DatabaseService().getGlobalStats(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final s = snapshot.data!;
        return GridView.count(
          padding: const EdgeInsets.all(25),
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            _statCard("REVENUS", "${s['totalSales']} F", Icons.payments_rounded, Colors.green),
            _statCard("COMMANDES", "${s['orderCount']}", Icons.shopping_cart_rounded, Colors.orange),
            _statCard("CLIENTS", "${s['userCount']}", Icons.people_rounded, Colors.blue),
            _statCard("CROISSANCE", "+15%", Icons.trending_up_rounded, Colors.purple),
          ],
        );
      },
    );
  }

  Widget _statCard(String t, String v, IconData i, Color c) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(i, color: c, size: 35),
          const SizedBox(height: 10),
          Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(t, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}

// =============================================================================
// 2. ONGLET : CATÉGORIES (Ajout / Suppression)
// =============================================================================
class AdminCategoryTab extends StatefulWidget {
  const AdminCategoryTab({super.key});
  @override
  State<AdminCategoryTab> createState() => _AdminCategoryTabState();
}

class _AdminCategoryTabState extends State<AdminCategoryTab> {
  final _catCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          TextField(
            controller: _catCtrl,
            decoration: InputDecoration(
              hintText: "Nom de catégorie...",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_box_rounded, color: Colors.indigo, size: 30),
                onPressed: () async {
                  if (_catCtrl.text.isNotEmpty) {
                    await DatabaseService().insertCategory({'name': _catCtrl.text, 'description': ''});
                    _catCtrl.clear();
                    setState(() {});
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 25),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: DatabaseService().getAllCategories(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final cats = snapshot.data!;
                return ListView.builder(
                  itemCount: cats.length,
                  itemBuilder: (context, i) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: ListTile(
                      leading: const Icon(Icons.folder_copy_rounded, color: Colors.amber),
                      title: Text(cats[i]['name'].toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.green), 
                                     onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductScreen(initialCatId: cats[i]['idCat'] as String))).then((_) => setState(() {}))),
                          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), 
                                     onPressed: () async {
                                       await DatabaseService().deleteCategory(cats[i]['idCat']);
                                       setState(() {});
                                     }),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// ONGLET 3 : INVENTAIRE (LISTE + SUPPRESSION + MODIFICATION)
// =============================================================================
class AdminInventoryTab extends StatefulWidget {
  const AdminInventoryTab({super.key});
  @override
  State<AdminInventoryTab> createState() => _AdminInventoryTabState();
}

class _AdminInventoryTabState extends State<AdminInventoryTab> {
  
  // --- MÉTHODE DE GESTION D'IMAGE INTELLIGENTE ---
  Widget _displayProductImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return const Icon(Icons.image, size: 30, color: Colors.grey);
    }

    if (imagePath.startsWith('http')) {
      // Image Cloud (Cloudinary / Firebase)
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.red),
      );
    } else {
      // Image Locale (Galerie)
      return Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.orange),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getAllProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Aucun produit en stock."));
        }

        final products = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: products.length,
          itemBuilder: (context, i) {
            final p = products[i];
            
            // Création de l'objet produit pour l'édition
            final productObj = Product(
              id: p['id'], 
              name: p['name'] ?? "Sans nom", 
              description: p['description'] ?? "", 
              unitPrice: (p['unitPrice'] as num).toDouble(), 
              quantityInStock: p['quantity_in_stock'] as int,
              quantityProduct: p['quantity_product'] ?? "1 unité", 
              idCat: p['idCat'] ?? "", 
              imageUrl: p['imageUrl']
            );

            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(25), 
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // 1. IMAGE DU PRODUIT
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        width: 70, 
                        height: 70, 
                        color: Colors.grey[50],
                        child: _displayProductImage(p['imageUrl']),
                      ),
                    ),
                    const SizedBox(width: 15),
                    
                    // 2. INFOS PRODUIT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['name'] ?? "Produit", 
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "${p['unitPrice']} F", 
                            style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Stock: ${p['quantity_in_stock']}", 
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    // 3. ACTIONS (EDIT & DELETE)
                    Column(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 28),
                          onPressed: () => Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (_) => EditProductScreen(product: productObj))
                          ).then((_) => setState(() {})),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 24),
                          onPressed: () => _confirmDelete(context, p['id'], p['name']),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Supprimer ?"),
        content: Text("Voulez-vous retirer '$name' du stock ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("ANNULER")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DatabaseService().deleteProduct(id);
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 4. ONGLET : LIVRAISONS (Suivi Colis)
// =============================================================================
class AdminDeliveryTab extends StatefulWidget {
  const AdminDeliveryTab({super.key});
  @override
  State<AdminDeliveryTab> createState() => _AdminDeliveryTabState();
}

class _AdminDeliveryTabState extends State<AdminDeliveryTab> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getAllDeliveries(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final list = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(25),
          itemCount: list.length,
          itemBuilder: (context, i) => Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: ListTile(
              title: Text("Commande #${list[i]['orderId']}"),
              subtitle: Text("Client: ${list[i]['customerName']}\nStatut: ${list[i]['status']}"),
              trailing: PopupMenuButton(
                icon: const Icon(Icons.local_shipping_rounded, color: Colors.indigo),
                onSelected: (val) async {
                  await DatabaseService().updateDeliveryStatus(list[i]['idLiv'] as String, val.toString());
                  setState(() {});
                },
                itemBuilder: (ctx) => [
                  // OPTION : EXPÉDIER
                  PopupMenuItem(
                    value: 'EXPÉDIÉ',
                    child: Row(
                      children: [
                        Icon(Icons.local_shipping_outlined, color: Colors.indigo[700], size: 22),
                        const SizedBox(width: 12),
                        const Text("Marquer comme Expédié"),
                      ],
                    ),
                  ),
                  
                  // OPTION : LIVRER
                  PopupMenuItem(
                    value: 'LIVRÉ',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline_rounded, color: Colors.green[700], size: 22),
                        const SizedBox(width: 12),
                        const Text("Marquer comme Livré"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// 5. ONGLET : COMPTES (Gestion Utilisateurs)
// =============================================================================
class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({super.key});
  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getAllUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final users = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(25),
          itemCount: users.length,
          itemBuilder: (context, i) {
            bool isBlocked = users[i]['status'] == 'BLOCKED';
            bool isAdmin = users[i]['adminRole'] != null;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: ListTile(
                title: Text("${users[i]['firstName']} ${users[i]['name']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(users[i]['email']),
                leading: Icon(isAdmin ? Icons.security_rounded : Icons.person_rounded, color: isBlocked ? Colors.red : Colors.green),
                trailing: isAdmin ? null : PopupMenuButton(
                  onSelected: (val) async {
                    if (val == 'status') await DatabaseService().updateUserStatus(users[i]['id'] as String, isBlocked ? 'ACTIVE' : 'BLOCKED');
                    if (val == 'delete') await DatabaseService().deleteUser(users[i]['id'] as String);
                    setState(() {});
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(value: 'status', child: Text(isBlocked ? "Débloquer" : "Bloquer")),
                    const PopupMenuItem(value: 'delete', child: Text("Supprimer", style: TextStyle(color: Colors.red))),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}