import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../widgets/client_card.dart';

class ClientListScreen extends StatelessWidget {
  final List<Client> clients = [
    Client(id: 1, name: "Fatima", email: "fatima@mail.com", phone: "060000"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Clients")),
      body: ListView.builder(
        itemCount: clients.length,
        itemBuilder: (context, index) {
          return ClientCard(client: clients[index]);
        },
      ),
    );
  }
}