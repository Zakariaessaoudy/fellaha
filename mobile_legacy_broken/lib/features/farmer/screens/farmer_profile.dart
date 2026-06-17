import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme2.dart';
import '../../../../shared/widgets/bottom_nav_bar.dart';
import '../../../../shared/widgets/top_app_bar.dart';
import 'package:mobile/core/router/app_router.dart';
import '../../client/services/auth_service.dart';

class FarmerProfileScreen extends StatelessWidget {
  const FarmerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const FellahTopAppBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeroHeader(context),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildMenuCard(context),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: FellahBottomNavBar(
        activeTab: NavTab.profil,
        onTabSelected: (tab) => navigateFellahTab(context, tab),
      ),
    );
  }

  // ── Hero Header ────────────────────────────────────────────────────────────
  Widget _buildHeroHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Column(
        children: [
          // ── Back
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Avatar
          Stack(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  color: AppColors.surfaceContainerHigh,
                ),
                child: const ClipOval(
                  child: Icon(Icons.person, size: 50, color: AppColors.primary),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Nom
          const Text(
            'Mohamed Ait Said',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),

          // ── Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Agriculteur',
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ── Localisation
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(
                Icons.location_on_outlined,
                color: Color(0xCCFFFFFF),
                size: 14,
              ),
              SizedBox(width: 4),
              Text(
                'Souss-Massa, Agadir',
                style: TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: 12,
                  color: Color(0xCCFFFFFF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Menu Card ──────────────────────────────────────────────────────────────
  Widget _buildMenuCard(BuildContext context) {
    final items = [
      _MenuItem(
        icon: Icons.person_outline,
        label: 'Mes informations',
        route: AppRouter.voirProfile,
      ),
      _MenuItem(
        icon: Icons.history_outlined,
        label: 'Historique des commandes',
      ),
      _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications'),
      _MenuItem(
        icon: Icons.translate_outlined,
        label: 'Langue (FR/AR)',
        trailing: _LangBadge(),
      ),
      _MenuItem(icon: Icons.info_outline, label: 'À propos'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ...items.asMap().entries.map((e) {
            final i = e.key;
            final item = e.value;
            return Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(i == 0 ? 20 : 0),
                    ),
                    onTap: () {
                      if (item.route != null)
                        Navigator.pushNamed(context, item.route!);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Icon(item.icon, size: 20, color: AppColors.secondary),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item.label,
                              style: const TextStyle(
                                fontFamily: 'WorkSans',
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          item.trailing ??
                              const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: AppColors.onSurfaceVariant,
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (i < items.length - 1)
                  Divider(
                    color: AppColors.outlineVariant.withOpacity(0.3),
                    height: 1,
                    indent: 54,
                  ),
              ],
            );
          }),

          Divider(color: AppColors.outlineVariant.withOpacity(0.3), height: 1),

          // ── Se déconnecter
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
              onTap: () => _confirmLogout(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.logout_outlined,
                      size: 20,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 14),
                    Text(
                      'Se déconnecter',
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Logout dialog ──────────────────────────────────────────────────────────
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: AppColors.surfaceContainerLowest,
        title: const Text(
          'Se déconnecter',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        content: const Text(
          'Voulez-vous vraiment vous déconnecter ?',
          style: TextStyle(
            fontFamily: 'WorkSans',
            color: AppColors.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService.logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: const Text(
              'Déconnecter',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helper classes ─────────────────────────────────────────────────────────────
class _MenuItem {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final String? route;
  const _MenuItem({
    required this.icon,
    required this.label,
    this.trailing,
    this.route,
  });
}

class _LangBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'FR',
          style: TextStyle(
            fontFamily: 'WorkSans',
            fontWeight: FontWeight.w700,
            fontSize: 11,
            color: AppColors.primary,
          ),
        ),
      ),
      const SizedBox(width: 6),
      const Icon(
        Icons.chevron_right,
        size: 18,
        color: AppColors.onSurfaceVariant,
      ),
    ],
  );
}
