import 'package:flutter/material.dart';
class ClientDetailsScreen extends StatelessWidget {
  final Client client;

  const ClientDetailsScreen({required this.client});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(client.name)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(client.email),
            Text(client.phone),
          ],
        ),
      ),
    );
  }
}