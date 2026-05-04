import 'package:flutter/material.dart';


class AddClientScreen extends StatelessWidget {
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Client")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(hint: "Name", controller: nameController),
            SizedBox(height: 10),
            CustomTextField(hint: "Email", controller: emailController),
            SizedBox(height: 20),
            CustomButton(
              text: "Save",
              onPressed: () {},
            )
          ],
        ),
      ),
    );
  }
}