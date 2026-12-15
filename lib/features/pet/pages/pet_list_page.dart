import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_avatar.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_status_view.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/common/widgets/skeleton_box.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/pet_dto.dart';
import '../pet_provider.dart';

class PetListPage extends StatefulWidget {
  const PetListPage({super.key});

  @override
  State<PetListPage> createState() => _PetListPageState();
}

class _PetListPageState extends State<PetListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PetProvider>().fetchPets();
    });
  }

  Future<void> _showDeleteDialog(PetDto pet) async {
    final s = S.of(context)!;
    final confirmed = await context.showAppDialog(
      title: s.deletePet,
      content: s.deletePetConfirm(pet.name),
      confirmText: s.delete,
      isDangerous: true,
    );
    if (confirmed != true || !mounted) return;

    final provider = context.read<PetProvider>();
    final success = await provider.deletePet(pet.id);
    if (mounted && success) {
      context.showAppToast(message: s.petDeleted, type: AppToastType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final provider = context.watch<PetProvider>();

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.petArchive,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary,
              size: 24,
            ),
            onPressed: () => context.push(AppRoutes.petEdit),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 600,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => provider.fetchPets(),
            child: provider.isLoading && provider.pets.isEmpty
                ? _buildSkeletonList()
                : provider.pets.isEmpty
                ? _buildEmptyState(s)
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    itemCount: provider.pets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final pet = provider.pets[index];
                      return _buildPetCard(s, pet);
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return SkeletonPulse(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, __) => const AppCard(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SkeletonBox(width: 68, height: 68, borderRadius: 34),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SkeletonBox(width: 82, height: 17, borderRadius: 6),
                        SizedBox(width: 8),
                        SkeletonBox(width: 44, height: 18, borderRadius: 6),
                      ],
                    ),
                    SizedBox(height: 10),
                    SkeletonBox(width: 156, height: 13, borderRadius: 5),
                    SizedBox(height: 8),
                    SkeletonBox(width: 126, height: 12, borderRadius: 5),
                  ],
                ),
              ),
              SizedBox(width: 8),
              SkeletonBox(width: 14, height: 14, borderRadius: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(S s) {
    return AppStatusView(
      icon: Icons.pets_rounded,
      iconSize: 72,
      message: s.noPetEmpty,
      actionLabel: s.addPet,
      actionIcon: Icons.add,
      actionStyle: AppStatusActionStyle.filled,
      scrollable: true,
      onAction: () => context.push(AppRoutes.petEdit),
    );
  }

  Widget _buildPetCard(S s, PetDto pet) {
    return Slidable(
      key: ValueKey(pet.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => _showDeleteDialog(pet),
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            borderRadius: BorderRadius.circular(20),
          ),
        ],
      ),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        onTap: () => context.push(AppRoutes.petEdit, extra: pet),
        child: Row(
          children: [
            AppAvatar(avatarUrl: pet.avatarDisplay, radius: 34),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          pet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          pet.petSex.getLocalizedLabel(s),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.petBreedWeight(
                      pet.breedName.isNotEmpty ? pet.breedName : s.unknown,
                      pet.weightKgStr,
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.petAgeActiveness(
                      pet.petActiveness.getLocalizedLabel(s),
                      pet.ageStr(s),
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textDisabled,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
