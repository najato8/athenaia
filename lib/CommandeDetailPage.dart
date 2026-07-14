import 'package:flutter/material.dart';

class CommandeDetailPage extends StatelessWidget {
  final String user;
  final String date;
  final String item;
  final int quantity;
  final String note;
  final String status;

  const CommandeDetailPage({
    super.key,
    required this.user,
    required this.date,
    required this.item,
    required this.quantity,
    required this.note,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails de la commande')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User: $user',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Date: $date', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text('Item: $item', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text('Quantity: $quantity', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text('Status: $status', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            const Text(
              'Note:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(note, style: const TextStyle(fontSize: 16)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    // Handle accept
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    // Handle reject
                  },
                  icon: const Icon(Icons.close),
                  label: const Text('Reject'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
