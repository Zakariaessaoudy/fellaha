import 'package:flutter/material.dart';
import '../../core/theme/app_theme2.dart';
import '../../core/router/app_router.dart';

class FellahTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? avatarUrl;

  const FellahTopAppBar({
    super.key,
    this.avatarUrl,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // ── Menu → ouvre le profil
                Material(
                  color: Colors.transparent,

                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => Navigator.pushNamed(
                        context, AppRouter.farmerProfile),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.menu,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'FELLAH',
                  style: AppTextStyles.brandLogo,
                ),
              ],
            ),
            // ── Avatar → ouvre aussi le profil
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => Navigator.pushNamed(
                    context, AppRouter.voirProfile),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryContainer,
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: avatarUrl != null
                        ? Image.network(
                            avatarUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _fallbackAvatar(),
                          )
                        : _fallbackAvatar(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackAvatar() {
    return Container(
      color: AppColors.surfaceContainerHigh,
      child: const Icon(
        Icons.person,
        color: AppColors.primary,
        size: 22,
      ),
    );
  }
}