import 'package:flutter/material.dart';
import 'analyze_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('FoalVision AI')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Welcome to FoalVision', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Text('Analyze foal photos, videos, and heartbeat audio offline.'),
            SizedBox(height: 18),
            ElevatedButton(
              child: Text('Analyze a Foal'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AnalyzeScreen())),
            ),
          ],
        ),
      ),
    );
  }
}