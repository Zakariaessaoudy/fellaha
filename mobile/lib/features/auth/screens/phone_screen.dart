import 'package:flutter/material.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';

class PhoneScreen extends StatelessWidget {
  final TextEditingController phoneController = TextEditingController();

  PhoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [

          // 🔹 HEADER
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Text(
              "Bienvenue sur FELLAH",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(height: 30),

          // 🔹 INPUT + BUTTON
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text("NUMÉRO DE TÉLÉPHONE"),
                SizedBox(height: 10),

                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: "+212 6XX XXX XXX",
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "Nous vous enverrons un code de vérification par SMS",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),

                SizedBox(height: 30),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRouter.otp);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    backgroundColor: AppColors.primary,   // 🔹 vert
                    foregroundColor: Colors.white,        // 🔥 TEXTE VISIBLE
                  ),
                  child: Text("Recevoir le code"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}