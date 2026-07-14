import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'ValiderCommandesPage.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class ManagerDashboard extends StatefulWidget {
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  const ManagerDashboard({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  int commandsToValidate = 0;
  int totalArticles = 0;
  String mostRequestedArticle = '';
  int mostRequestedQuantity = 0;
  int acceptedCommands = 0;
  int rejectedCommands = 0;
  bool loading = true;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _stockItemController = TextEditingController();
  final TextEditingController _stockQtyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() => loading = true);
    try {
      final commandsRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/commands_to_validate'),
      );
      final commandsData = jsonDecode(commandsRes.body);
      commandsToValidate = commandsData['count'] ?? 0;

      final articlesRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/total_articles'),
      );
      final articlesData = jsonDecode(articlesRes.body);
      totalArticles = articlesData['count'] ?? 0;

      final mostReqRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/most_requested_item'),
      );
      final mostReqData = jsonDecode(mostReqRes.body);
      mostRequestedArticle = mostReqData['name'] ?? '';
      mostRequestedQuantity = mostReqData['quantity'] ?? 0;

      final acceptedRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/accepted_commands_count'),
      );
      final acceptedData = jsonDecode(acceptedRes.body);
      acceptedCommands = acceptedData['count'] ?? 0;

      final rejectedRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/rejected_commands_count'),
      );
      final rejectedData = jsonDecode(rejectedRes.body);
      rejectedCommands = rejectedData['count'] ?? 0;
    } catch (e) {
      commandsToValidate = 0;
      totalArticles = 0;
      mostRequestedArticle = '';
      mostRequestedQuantity = 0;
      acceptedCommands = 0;
      rejectedCommands = 0;
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Welcome, Manager ${widget.user['name'] ?? ''}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: Colors.blue[700],
        children: [
          SpeedDialChild(
            child: const Icon(Icons.add_comment_outlined),
            label: 'New Special Request',
            onTap: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text('New Special Request'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                            ),
                          ),
                          TextField(
                            controller: _descController,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                            ),
                            maxLines: 3,
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await http.post(
                              Uri.parse(
                                'http://127.0.0.1:8000/special_requests',
                              ),
                              headers: {'Content-Type': 'application/json'},
                              body: jsonEncode({
                                'manager_id': widget.user['id'],
                                'title': _titleController.text,
                                'description': _descController.text,
                              }),
                            );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Special request submitted!'),
                              ),
                            );
                          },
                          child: const Text('Submit'),
                        ),
                      ],
                    ),
              );
            },
          ),
          SpeedDialChild(
            child: const Icon(Icons.add_box_outlined),
            label: 'Add to Stock',
            onTap: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text('Add to Stock'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: _stockItemController,
                            decoration: const InputDecoration(
                              labelText: 'Article Name',
                            ),
                          ),
                          TextField(
                            controller: _stockQtyController,
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await http.post(
                              Uri.parse('http://127.0.0.1:8000/articles'),
                              headers: {'Content-Type': 'application/json'},
                              body: jsonEncode({
                                'title': _stockItemController.text,
                                'quantity':
                                    int.tryParse(_stockQtyController.text) ?? 0,
                              }),
                            );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Article added to stock!'),
                              ),
                            );
                            fetchDashboardData();
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
              );
            },
          ),
        ],
      ),
      body:
          loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Dashboard Overview",
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.blue[900],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Divider(thickness: 1.2),
                    const SizedBox(height: 24),
                    Expanded(
                      child: GridView(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 28,
                              mainAxisSpacing: 28,
                              childAspectRatio: 1.25,
                            ),
                        children: [
                          _dashboardCard(
                            color: Colors.blue[50],
                            icon: Icons.assignment_turned_in_outlined,
                            iconColor: Colors.blue[700],
                            title: "Commands to Validate",
                            value: "$commandsToValidate",
                            button: OutlinedButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            const ValiderCommandesPage(),
                                  ),
                                );
                                fetchDashboardData();
                              },
                              child: const Text("View"),
                            ),
                          ),
                          _dashboardCard(
                            color: Colors.green[50],
                            icon: Icons.inventory_2_outlined,
                            iconColor: Colors.green[700],
                            title: "Total Articles",
                            value: "$totalArticles",
                          ),
                          _dashboardCard(
                            color: Colors.yellow[50],
                            icon: Icons.star_outline,
                            iconColor: Colors.amber[800],
                            title: "Most Requested",
                            value:
                                mostRequestedArticle.isNotEmpty
                                    ? "$mostRequestedArticle\nQty: $mostRequestedQuantity"
                                    : "N/A",
                          ),
                          _dashboardCard(
                            color: Colors.purple[50],
                            icon: Icons.check_circle_outline,
                            iconColor: Colors.purple[700],
                            title: "Validated",
                            value: "$acceptedCommands",
                          ),
                          _dashboardCard(
                            color: Colors.red[50],
                            icon: Icons.cancel_outlined,
                            iconColor: Colors.red[700],
                            title: "Rejected",
                            value: "$rejectedCommands",
                          ),
                          _dashboardCard(
                            color: Colors.orange[50],
                            icon: Icons.list_alt_outlined,
                            iconColor: Colors.orange[700],
                            title: "Special Requests",
                            value: "Manage",
                            button: OutlinedButton.icon(
                              icon: const Icon(Icons.list_alt_outlined),
                              label: const Text("View"),
                              onPressed: () async {
                                await showDialog(
                                  context: context,
                                  builder:
                                      (context) => SpecialRequestsDialog(
                                        managerId: widget.user['id'],
                                      ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _dashboardCard({
    required Color? color,
    required IconData icon,
    required Color? iconColor,
    required String title,
    required String value,
    Widget? button,
  }) {
    return Card(
      color: color,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 38, color: iconColor ?? Colors.blueGrey),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                height: 1.2,
              ),
            ),
            if (button != null) ...[const SizedBox(height: 16), button],
          ],
        ),
      ),
    );
  }
}

class SpecialRequestsDialog extends StatefulWidget {
  final int managerId;
  const SpecialRequestsDialog({super.key, required this.managerId});

  @override
  State<SpecialRequestsDialog> createState() => _SpecialRequestsDialogState();
}

class _SpecialRequestsDialogState extends State<SpecialRequestsDialog> {
  List<dynamic> requests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    setState(() => loading = true);
    final res = await http.get(
      Uri.parse('http://127.0.0.1:8000/special_requests/${widget.managerId}'),
    );
    if (res.statusCode == 200) {
      requests = jsonDecode(res.body);
    } else {
      requests = [];
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('My Special Requests'),
      content:
          loading
              ? const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
              : SizedBox(
                width: 400,
                child:
                    requests.isEmpty
                        ? const Text('No special requests found.')
                        : ListView.builder(
                          shrinkWrap: true,
                          itemCount: requests.length,
                          itemBuilder: (context, index) {
                            final req = requests[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                title: Text(req['title']),
                                subtitle: Text(req['description']),
                                trailing: Text(req['status']),
                              ),
                            );
                          },
                        ),
              ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
