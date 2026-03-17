import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kippa/camera_page.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/theme_provider.dart';
import '../widgets/vault_card.dart';
import 'add_record_screen.dart';
import 'scan_receipt_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  late AnimationController _fabAnimController;
  late Animation<double> _fabScaleAnim;

  @override
  void initState() {
    super.initState();

    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.9,
      upperBound: 1.0,
      value: 1.0,
    );

    _fabScaleAnim = CurvedAnimation(
      parent: _fabAnimController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _fabAnimController.dispose();
    super.dispose();
  }

  void _navigateToAddRecord() async {
    await _fabAnimController.reverse();
    await _fabAnimController.forward();

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddRecordScreen()),
    );
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, size: 28),
                title: Text(
                  "Scan Receipt",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  "Capture receipt and auto detect details",
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ScanReceiptScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),

              ListTile(
                leading: const Icon(Icons.edit_note_rounded, size: 28),
                title: Text(
                  "Add Manually",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  "Enter bill or receipt details manually",
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _navigateToAddRecord();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _logout() async {
    await _authService.signOut();
  }

  /// 🔹 Convert Firestore Timestamp → String date
  String? _formatDueDate(dynamic dueDate) {
    if (dueDate == null) return null;

    if (dueDate is Timestamp) {
      final date = dueDate.toDate();
      return "${date.day}/${date.month}/${date.year}";
    }

    if (dueDate is String) {
      return dueDate;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Kippa',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsHeader(isDark),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestoreService.getRecords(),
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return _buildEmptyState(isDark);
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: docs.length,
                  itemBuilder: (ctx, i) {

                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;

                    return VaultCard(
                      title: data['title'] ?? 'Untitled',
                      details: data['details'] ?? '',
                      dueDate: _formatDueDate(data['dueDate']),
                      imageUrl: data['imageUrl'],
                      onDelete: () => _firestoreService.deleteRecord(doc.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnim,
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF00C2FF),
          onPressed: _showAddOptions,
          child: const Icon(Icons.add_rounded, size: 30),
        ),
      ),
    );
  }

  Widget _buildStatsHeader(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E2A78), Color(0xFF0D1B5E)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestoreService.getRecords(),
              builder: (ctx, snap) {

                final count = snap.data?.docs.length ?? 0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Vault',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),

                    Text(
                      '$count Records',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const Icon(
            Icons.lock,
            color: Color(0xFF00C2FF),
            size: 28,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Text(
        "No records yet",
        style: GoogleFonts.poppins(
          fontSize: 16,
          color: isDark ? Colors.white54 : Colors.black54,
        ),
      ),
    );
  }
}