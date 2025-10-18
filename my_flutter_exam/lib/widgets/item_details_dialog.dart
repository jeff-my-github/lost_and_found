import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ItemDetailsDialog extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  const ItemDetailsDialog({required this.docId, required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data['imageUrl'] != null)
              Image.network(data['imageUrl'], height: 180, fit: BoxFit.cover),
            const SizedBox(height: 8),
            Text(
              data['title'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text('Location: ${data['location'] ?? ''}'),
            Text('Category: ${data['category'] ?? ''}'),
            Text('Status: ${data['status'] ?? ''}'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close')),
                ElevatedButton(
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) return;
                    await FirebaseFirestore.instance.collection('claims').add({
                      'itemId': docId,
                      'userId': user.uid,
                      'status': 'pending',
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Claim request sent')),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Claim'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
