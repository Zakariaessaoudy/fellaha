import 'package:flutter/material.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});


  Widget buildBox() {
    return Container(
      width: 45,
      height: 55,
      margin: EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary),
      ),
      child: Center(
        child: Text(
          "*",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }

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
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(40),
              ),
            ),
            child: Text(
              "Vérification",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(height: 40),

          Text("Entrez le code envoyé"),
          SizedBox(height: 5),
          Text("+212 6XX XXX XXX", style: TextStyle(color: Colors.grey)),

          SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (_) => buildBox()),
          ),

          SizedBox(height: 20),

          Text(
            "Renvoyer le code dans 04:32",
            style: TextStyle(color: Colors.grey),
          ),

          SizedBox(height: 40),

          ElevatedButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, AppRouter.role);
            },
           style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    backgroundColor: AppColors.primary,   // 🔹 vert
                    foregroundColor: Colors.white,        // 🔥 TEXTE VISIBLE
                  ),
            child: Text("VÉRIFIER"),
          ),

          SizedBox(height: 20),

          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Modifier le numéro"),
          ),
        ],
      ),
    );
  }
}