import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text("Mes Achats SOKO", 
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF311B92),
      ),
      body: auth.currentUser == null 
        ? const Center(child: Text("Veuillez vous connecter"))
        : FutureBuilder<List<Map<String, dynamic>>>(
            future: DatabaseService().getCustomerOrders(auth.currentUser!.id!),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final order = snapshot.data![index];
                  return _buildOrderCard(context, order);
                },
              );
            },
          ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    // Formatage propre de la date
    String dateRaw = order['order_date_time'] ?? DateTime.now().toIso8601String();
    String formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(dateRaw));

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFF3E5F5),
          child: Icon(Icons.receipt_long_outlined, color: Colors.purple),
        ),
        title: Text("Commande #${order['id'].toString().substring(0, 5)}", 
          style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(formattedDate, style: const TextStyle(fontSize: 12)),
        trailing: Text("${order['total_amount']} F", 
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
        
        children: [
          const Divider(indent: 20, endIndent: 20),
          // Chargement des articles de la commande
          FutureBuilder<List<Map<String, dynamic>>>(
            future: DatabaseService().getOrderLines(order['id']), // L'ID est une String
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const LinearProgressIndicator();
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Column(
                  children: snapshot.data!.map((item) => ListTile(
                    dense: true,
                    title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text("${item['priceAtPurchase']} FCFA"),
                    trailing: Text("x${item['quantity']}", 
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  )).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[200]),
          const SizedBox(height: 20),
          const Text("Vous n'avez pas encore passé de commande.", 
            style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}