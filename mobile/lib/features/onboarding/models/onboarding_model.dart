

import 'package:flutter/material.dart';


class OnboardingModel {
  const OnboardingModel({
    required this.illustration,
    required this.title,
    required this.description,
    required this.bgColor,
    required this.blobColor,
  });

  final String illustration;
  final String title;
  final String description;
  final Color bgColor;
  final Color blobColor;

  /// Les 3 pages extraites des HTML
  static const List<OnboardingModel> pages = [
    OnboardingModel(
      illustration: 'assets/images/onboarding_1.png',
      title: 'Vendez vos produits directement',
      description: 'Sans intermédiaires, fixez vos prix et touchez plus de clients',
      bgColor: Color(0xFFEAF7EB),
      blobColor: Color(0xFFA3F69C),
    ),
    OnboardingModel(
      illustration: 'assets/images/onboarding_2.png',
      title: 'Achetez frais et local',
      description: 'Des produits de qualité directement du producteur marocain',
      bgColor: Color(0xFFEAF7EB),
      blobColor: Color(0xFFA3F69C),
    ),
    OnboardingModel(
      illustration: 'assets/images/onboarding_3.png',
      title: 'Livraison simple et paiement à la réception',
      description: 'Payez en espèces à la livraison, sans carte bancaire nécessaire',
      bgColor: Color(0xFFEAF7EB),
      blobColor: Color(0xFFA3F69C),
    ),
  ];
}
