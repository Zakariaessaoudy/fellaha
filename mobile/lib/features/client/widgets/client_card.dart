import 'package:flutter/material.dart';
import '../models/client_model.dart';

class ClientCard extends StatelessWidget {
  final Client client;

  const ClientCard({required this.client});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(client.name),
        subtitle: Text(client.email),
        trailing: Icon(Icons.arrow_forward),
      ),
    );
  }
}