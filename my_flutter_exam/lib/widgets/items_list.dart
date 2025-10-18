import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'item_details_dialog.dart';

class ItemsList extends StatelessWidget {
  final String type; // 'lost' or 'found'
  const ItemsList({required this.type, super.key});

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('items')
        .where('type', isEqualTo: type)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text('No $type items yet'));
        }
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final d = docs[index];
            final data = d.data() as Map<String, dynamic>;
            return Card(
              child: ListTile(
                leading: data['imageUrl'] != null
                    ? Image.network(data['imageUrl'], width: 56, height: 56, fit: BoxFit.cover)
                    : const Icon(Icons.image_not_supported),
                title: Text(data['title'] ?? 'No Title'),
                subtitle: Text('${data['location'] ?? 'Unknown'} • ${data['status'] ?? 'Open'}'),
                trailing: Text(data['date'] ?? ''),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => ItemDetailsDialog(docId: d.id, data: data),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
