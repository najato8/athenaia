import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:athenaia/contenustock.dart';

class DirectorDashboard extends StatefulWidget {
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  const DirectorDashboard({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<DirectorDashboard> createState() => _DirectorDashboardState();
}

class _DirectorDashboardState extends State<DirectorDashboard> {
  int totalCommands = 0;
  String mostRequestedItem = '';
  int mostRequestedQuantity = 0;
  bool loading = true;
  List<Map<String, dynamic>> commandsPerMonth = [];
  List<Map<String, dynamic>> mostRequestedPerMonth = [];

  @override
  void initState() {
    super.initState();
    fetchAllDashboardData();
  }

  Future<void> fetchAllDashboardData() async {
    setState(() => loading = true);
    try {
      // Total commands
      final totalRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/total_commands'),
      );
      final totalData = jsonDecode(totalRes.body);
      totalCommands = totalData['total_commands'] ?? 0;

      // Most requested item
      final mostRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/most_requested_item'),
      );
      final mostData = jsonDecode(mostRes.body);
      mostRequestedItem = mostData['name'] ?? '';
      mostRequestedQuantity = mostData['quantity'] ?? 0;

      // Commands per month
      final commandsRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/commands_per_month'),
      );
      commandsPerMonth = List<Map<String, dynamic>>.from(
        jsonDecode(commandsRes.body),
      );

      // Most requested item per month
      final mostReqRes = await http.get(
        Uri.parse('http://127.0.0.1:8000/most_requested_item_per_month'),
      );
      mostRequestedPerMonth = List<Map<String, dynamic>>.from(
        jsonDecode(mostReqRes.body),
      );
    } catch (e) {
      print('Error fetching dashboard data: $e');
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Welcome, Director ${widget.user['name']}')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF1976D2), // Flutter blue
              ),
              child: Text(
                'Director Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.inventory, color: Color(0xFF1976D2)),
              title: const Text(
                'View Stock',
                style: TextStyle(color: Color(0xFF263238)),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ContenuStockPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFF1976D2)),
              title: const Text(
                'Logout',
                style: TextStyle(color: Color(0xFF263238)),
              ),
              onTap: () {
                widget.onLogout();
              },
            ),
          ],
        ),
      ),
      body:
          loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            color: Colors.blue[50],
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  const Text(
                                    "Total Commands",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "$totalCommands",
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Card(
                            color: Colors.yellow[50],
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  const Text(
                                    "Most Requested Item",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    mostRequestedItem,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Quantity: $mostRequestedQuantity",
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      "Monthly Commands",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: CommandsBarChart(data: commandsPerMonth),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      "Monthly Most Requested Items",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: MostRequestedBarChart(data: mostRequestedPerMonth),
                    ),
                  ],
                ),
              ),
    );
  }
}

class CommandsBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const CommandsBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No data available'));
    }
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                // Defensive: Only show a label if idx is a valid index and monthStr is long enough
                if (data.isEmpty || idx < 0 || idx >= data.length) {
                  return const SizedBox();
                }
                final monthStr = data[idx]['month'] ?? '';
                if (monthStr.length < 7) return Text(monthStr); // fallback
                return Text(monthStr.substring(5, 7));
              },
            ),
          ),
        ),
        barGroups: [
          for (int i = 0; i < data.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: double.tryParse(data[i]['total'].toString()) ?? 0,
                  color: Colors.blue,
                  width: 18,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class MostRequestedBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const MostRequestedBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No data available'));
    }
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                // Defensive: Only show a label if idx is a valid index and monthStr is long enough
                if (data.isEmpty || idx < 0 || idx >= data.length) {
                  return const SizedBox();
                }
                final monthStr = data[idx]['month'] ?? '';
                if (monthStr.length < 7) return Text(monthStr); // fallback
                return Text(monthStr.substring(5, 7));
              },
            ),
          ),
        ),
        barGroups: [
          for (int i = 0; i < data.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: double.tryParse(data[i]['total'].toString()) ?? 0,
                  color: Colors.orange,
                  width: 18,
                ),
              ],
              barsSpace: 4,
            ),
        ],
      ),
    );
  }
}
