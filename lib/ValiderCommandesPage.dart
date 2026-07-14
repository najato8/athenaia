import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'CommandeDetailPage.dart';

class ValiderCommandesPage extends StatefulWidget {
  const ValiderCommandesPage({super.key});

  @override
  State<ValiderCommandesPage> createState() => _ValiderCommandesPageState();
}

class _ValiderCommandesPageState extends State<ValiderCommandesPage> {
  List<Map<String, dynamic>> orders = [];
  String selectedStatus = 'All';
  bool loading = true;
  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    setState(() => loading = true);
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/commands_report'),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        orders = data.cast<Map<String, dynamic>>();
      } else {
        orders = [];
      }
    } catch (e) {
      orders = [];
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders =
        orders.where((order) {
          final matchesStatus =
              selectedStatus == 'All' ||
              (order['status']?.toLowerCase() == selectedStatus.toLowerCase());
          final matchesSearch =
              searchQuery.isEmpty ||
              (order['user']?.toLowerCase().contains(searchQuery) ?? false) ||
              (order['item']?.toLowerCase().contains(searchQuery) ?? false);
          return matchesStatus && matchesSearch;
        }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Valider les commandes')),
      body:
          loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Search bar and filter dropdown
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: 'Search orders...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                searchQuery = value.toLowerCase();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        DropdownButton<String>(
                          value: selectedStatus,
                          items:
                              ['All', 'Pending', 'Accepted', 'Rejected']
                                  .map(
                                    (status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedStatus = value!;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Order list
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16.0),
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: ListTile(
                              title: Text(order['user'] ?? 'Unknown User'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Date: ${order['date'] ?? 'N/A'}'),
                                  Text('Item: ${order['item'] ?? 'N/A'}'),
                                  Text(
                                    'Quantity: ${order['quantity']?.toString() ?? 'N/A'}',
                                  ),
                                  Text('Status: ${order['status'] ?? 'N/A'}'),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.green,
                                    ),
                                    onPressed: () async {
                                      final orderId = order['id'];
                                      final response = await http.put(
                                        Uri.parse(
                                          'http://127.0.0.1:8000/orders/$orderId/status',
                                        ),
                                        headers: {
                                          'Content-Type': 'application/json',
                                        },
                                        body: jsonEncode({
                                          'status': 'accepted',
                                        }),
                                      );
                                      if (response.statusCode == 200) {
                                        fetchOrders(); // Refresh the list after updating
                                      } else {
                                        // Optionally show an error message
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Failed to update status',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      final orderId = order['id'];
                                      final response = await http.put(
                                        Uri.parse(
                                          'http://127.0.0.1:8000/orders/$orderId/status',
                                        ),
                                        headers: {
                                          'Content-Type': 'application/json',
                                        },
                                        body: jsonEncode({
                                          'status': 'rejected',
                                        }),
                                      );
                                      if (response.statusCode == 200) {
                                        fetchOrders(); // Refresh the list after updating
                                      } else {
                                        // Optionally show an error message
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Failed to update status',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => CommandeDetailPage(
                                          user: order['user'] ?? '',
                                          date: order['date'] ?? '',
                                          item: order['item'] ?? '',
                                          quantity: order['quantity'] ?? 0,
                                          note: order['note'] ?? '',
                                          status: order['status'] ?? '',
                                        ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
