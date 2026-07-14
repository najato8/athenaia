import 'package:flutter/material.dart';
import 'article.dart';
import 'stock_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<bool> createOrder(int userId, int articleId, int quantity) async {
  final response = await http.post(
    Uri.parse('http://127.0.0.1:8000/orders'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'user_id': userId,
      'article_id': articleId,
      'quantity': quantity,
    }),
  );
  return response.statusCode == 201;
}

class UserHome extends StatefulWidget {
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  const UserHome({super.key, required this.user, required this.onLogout});

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  List<Article> articles = [];
  List<Map<String, dynamic>> panier =
      []; // Each item: {'article': Article, 'quantity': int}

  @override
  void initState() {
    super.initState();
    loadArticles();
  }

  void loadArticles() async {
    final fetchedArticles = await StockService.getArticles();
    setState(() {
      articles = fetchedArticles;
    });
  }

  void addToPanier(Article article, int quantity) {
    setState(() {
      panier.add({'article': article, 'quantity': quantity});
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${article.name} x$quantity ajouté au panier")),
    );
  }

  void validerCommande() async {
    if (panier.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Le panier est vide.")));
      return;
    }

    bool allSuccess = true;
    for (final item in panier) {
      final article = item['article'] as Article;
      final quantity = item['quantity'] as int;
      bool success = await createOrder(
        widget.user['id'],
        int.parse(article.id.toString()),
        quantity,
      );
      if (!success) allSuccess = false;
    }

    setState(() {
      panier.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allSuccess
              ? "Commande envoyée au magasinier."
              : "Une ou plusieurs commandes ont échoué.",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Welcome, ${widget.user['role'].toString().capitalize()} ${widget.user['name']}',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              showDialog(
                context: context,
                builder:
                    (_) => AlertDialog(
                      title: const Text("Cart"),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children:
                            panier
                                .map(
                                  (e) => Text(
                                    "${e['article'].name} x${e['quantity']}",
                                  ),
                                )
                                .toList(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Close"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            validerCommande();
                          },
                          child: const Text("Submit Order"),
                        ),
                      ],
                    ),
              );
            },
          ),
        ],
      ),
      body:
          articles.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // 3 items per row
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio:
                        0.8, // Makes the card a bit taller than wide
                  ),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    return GestureDetector(
                      onTap: () {
                        int quantity = 1;
                        showDialog(
                          context: context,
                          builder:
                              (_) => AlertDialog(
                                title: Text(article.name),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (article.imageUrl.isNotEmpty)
                                      Image.network(
                                        article.imageUrl,
                                        width: 120,
                                        height: 120,
                                      ),
                                    const SizedBox(height: 8),
                                    Text(article.description),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Text('Quantity:'),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextField(
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                              border: OutlineInputBorder(),
                                              isDense: true,
                                              contentPadding: EdgeInsets.all(8),
                                            ),
                                            onChanged: (val) {
                                              quantity = int.tryParse(val) ?? 1;
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      addToPanier(article, quantity);
                                      Navigator.pop(context);
                                    },
                                    child: const Text("Add to Cart"),
                                  ),
                                ],
                              ),
                        );
                      },
                      child: Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child:
                                    article.imageUrl.isNotEmpty
                                        ? Image.network(
                                          article.imageUrl,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Icon(
                                                    Icons.broken_image,
                                                    size: 60,
                                                  ),
                                        )
                                        : const Icon(Icons.image, size: 60),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              child: Text(
                                article.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
    );
  }
}

extension StringCasingExtension on String {
  String capitalize() =>
      isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : '';
}
