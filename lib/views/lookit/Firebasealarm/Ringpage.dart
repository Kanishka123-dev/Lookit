import 'package:flutter/material.dart';

class RingPage extends StatelessWidget {
  final Map<String, dynamic> notificationData;

  const RingPage({super.key, required this.notificationData});

  @override
  Widget build(BuildContext context) {
    String title = notificationData['content'] ?? 'Alarm';
    String type = notificationData['notification_type'] ?? '';
    String? image = notificationData['image'];

    return Scaffold(
      backgroundColor: Colors.deepPurple.shade900,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Optional image
            if (image != null && image.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(image),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 40),

            // Alarm Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Alarm Type
            Text(
              type,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 60),

            // Ring / Dismiss Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Dismiss Button
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // dismiss alarm
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Dismiss',
                    style: TextStyle(fontSize: 18),
                  ),
                ),

                // Ring Button
                ElevatedButton(
                  onPressed: () {
                    // TODO: Add ring logic (play sound)
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Ring',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
