import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/donation_service.dart';

/// Shows the food photo for a donation, or a placeholder if there is none.
class DonationPhoto extends StatefulWidget {
  const DonationPhoto({super.key, required this.donationId});

  final String donationId;

  @override
  State<DonationPhoto> createState() => _DonationPhotoState();
}

class _DonationPhotoState extends State<DonationPhoto> {
  late final Future<Uint8List?> _photo = DonationService().getDonationPhoto(widget.donationId);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 200,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: FutureBuilder<Uint8List?>(
          future: _photo,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final bytes = snapshot.data;
            if (bytes == null) {
              return const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fastfood, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No photo available', style: TextStyle(color: Colors.grey)),
                ],
              );
            }
            return Image.memory(bytes, fit: BoxFit.cover, semanticLabel: 'Photo of the donated food');
          },
        ),
      ),
    );
  }
}
