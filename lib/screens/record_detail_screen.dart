import 'package:flutter/material.dart';

class RecordDetailScreen extends StatelessWidget {
  final String title;
  final String description;
  final String? dueDate;
  final String? imageUrl;

  const RecordDetailScreen({
    super.key,
    required this.title,
    required this.description,
    this.dueDate,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Record Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// IMAGE
            if (imageUrl != null && imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(imageUrl!),
              ),

            const SizedBox(height: 20),

            /// TITLE
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// DESCRIPTION
            Text(
              description,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            /// DUE DATE
            if (dueDate != null && dueDate!.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.calendar_today),
                  const SizedBox(width: 8),
                  Text(
                    "Due Date: $dueDate",
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}