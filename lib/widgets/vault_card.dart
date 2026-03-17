import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/record_detail_screen.dart';

class VaultCard extends StatefulWidget {
  final String title;
  final String details;
  final String? dueDate;
  final String? imageUrl;
  final VoidCallback onDelete;

  const VaultCard({
    super.key,
    required this.title,
    required this.details,
    this.dueDate,
    this.imageUrl,
    required this.onDelete,
  });

  @override
  State<VaultCard> createState() => _VaultCardState();
}

class _VaultCardState extends State<VaultCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _elevationAnimation = Tween<double>(begin: 2, end: 8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isDueSoon() {
    if (widget.dueDate == null || widget.dueDate!.isEmpty) return false;

    try {
      final parts = widget.dueDate!.split('/');

      if (parts.length == 3) {
        final due = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );

        final now = DateTime.now();

        return due.difference(now).inDays <= 7 && due.isAfter(now);
      }
    } catch (_) {}

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const primaryColor = Color(0xFF1E2A78);
    const accentColor = Color(0xFF00C2FF);

    final dueSoon = _isDueSoon();

    return AnimatedBuilder(
      animation: _elevationAnimation,
      builder: (context, child) {
        return Card(
          elevation: _elevationAnimation.value,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: child,
        );
      },
      child: MouseRegion(
        onEnter: (_) => _controller.forward(),
        onExit: (_) => _controller.reverse(),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecordDetailScreen(
                  title: widget.title,
                  description: widget.details,
                  dueDate: widget.dueDate,
                  imageUrl: widget.imageUrl,
                ),
              ),
            );
          },
          onTapDown: (_) => _controller.forward(),
          onTapUp: (_) => _controller.reverse(),
          onTapCancel: () => _controller.reverse(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ICON BADGE
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [primaryColor, accentColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// TITLE + DETAILS
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : primaryColor,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            widget.details,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 8),

                          /// IMAGE PREVIEW
                          if (widget.imageUrl != null &&
                              widget.imageUrl!.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                widget.imageUrl!,
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                        ],
                      ),
                    ),

                    /// DELETE BUTTON
                    IconButton(
                      onPressed: () => _showDeleteDialog(context),
                      icon: Icon(
                        Icons.delete_outline,
                        color: isDark ? Colors.white38 : Colors.black38,
                        size: 20,
                      ),
                      tooltip: 'Delete record',
                    ),
                  ],
                ),

                /// DUE DATE CHIP
                if (widget.dueDate != null && widget.dueDate!.isNotEmpty) ...[
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: dueSoon
                          ? Colors.orange.withOpacity(0.15)
                          : accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          dueSoon
                              ? Icons.warning_amber_rounded
                              : Icons.calendar_today_outlined,
                          size: 13,
                          color: dueSoon ? Colors.orange : accentColor,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          dueSoon
                              ? 'Due soon: ${widget.dueDate}'
                              : 'Due: ${widget.dueDate}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: dueSoon ? Colors.orange : accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Delete Record',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete "${widget.title}"?',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDelete();
            },
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}