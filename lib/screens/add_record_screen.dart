// lib/screens/add_record_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen>
    with SingleTickerProviderStateMixin {

  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _dueDateController = TextEditingController();

  final _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  DateTime? _selectedDate;

  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeIn =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _titleController.dispose();
    _detailsController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 10),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF1E2A78),
              onPrimary: Colors.white,
              surface: Theme.of(context).cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;

        _dueDateController.text =
        '${picked.day.toString().padLeft(2, '0')}/'
            '${picked.month.toString().padLeft(2, '0')}/'
            '${picked.year}';
      });
    }
  }

  Future<void> _saveRecord() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {

      await _firestoreService.addRecord(
        title: _titleController.text.trim(),
        details: _detailsController.text.trim(),
        dueDate: _selectedDate, // ✅ FIXED (DateTime instead of String)
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Record saved successfully!',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: const Color(0xFF00C2FF),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        Navigator.pop(context);
      }

    } catch (e) {

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error saving record: $e',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }

    } finally {

      if (mounted) {
        setState(() => _isLoading = false);
      }

    }
  }

  @override
  Widget build(BuildContext context) {

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Vault Record',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: FadeTransition(
        opacity: _fadeIn,
        child: SlideTransition(
          position: _slideUp,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  Container(
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E2A78), Color(0xFF00C2FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.white70,
                          size: 20,
                        ),
                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            'Store receipts, licenses, warranties, policies, and more.',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  _buildLabel('Title *'),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _titleController,
                    style: GoogleFonts.poppins(fontSize: 14),

                    decoration: InputDecoration(
                      hintText: 'e.g. Car Insurance Policy',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark
                            ? Colors.white38
                            : Colors.black38,
                      ),
                      prefixIcon:
                      const Icon(Icons.title_outlined, size: 20),
                    ),

                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Details *'),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _detailsController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    maxLines: 4,

                    decoration: InputDecoration(
                      hintText:
                      'Add any notes, policy numbers, or relevant details...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark
                            ? Colors.white38
                            : Colors.black38,
                      ),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 60),
                        child: Icon(
                          Icons.description_outlined,
                          size: 20,
                        ),
                      ),
                      alignLabelWithHint: true,
                    ),

                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter details';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Due / Expiry Date (Optional)'),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _dueDateController,
                    readOnly: true,
                    onTap: _pickDate,
                    style: GoogleFonts.poppins(fontSize: 14),

                    decoration: InputDecoration(
                      hintText: 'Select a date',

                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark
                            ? Colors.white38
                            : Colors.black38,
                      ),

                      prefixIcon: const Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                      ),

                      suffixIcon: _dueDateController.text.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          setState(() {
                            _dueDateController.clear();
                            _selectedDate = null;
                          });
                        },
                      )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 36),

                  SizedBox(
                    height: 52,

                    child: ElevatedButton.icon(
                      onPressed:
                      _isLoading ? null : _saveRecord,

                      icon: _isLoading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(
                        Icons.save_rounded,
                        size: 20,
                      ),

                      label: Text(
                        _isLoading
                            ? 'Saving...'
                            : 'Save Vault Record',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    height: 52,

                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),

                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),

                        side: BorderSide(
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFF1E2A78)
                              .withOpacity(0.3),
                        ),
                      ),

                      child: Text(
                        'Cancel',

                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? Colors.white60
                              : const Color(0xFF1E2A78),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).brightness ==
            Brightness.dark
            ? Colors.white70
            : const Color(0xFF1E2A78),
      ),
    );
  }
}