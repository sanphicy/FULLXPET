import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_status_view.dart';
import '../models/feeder_audio_dto.dart';
import '../viewmodels/feeder_audio_viewmodel.dart';
import '../widgets/feeder_audio_record_sheet.dart';

class FeederAudioPage extends StatelessWidget {
  const FeederAudioPage({super.key});

  Future<void> _showRenameDialog(BuildContext context, FeederAudioViewModel vm, FeederAudioItemDto item) async {
    final s = S.of(context)!;
    final newName = await context.showAppInputDialog(
      title: s.renameRecording,
      initialValue: item.name,
      hintText: s.enterNewRecordingName,
      confirmText: s.save,
      maxLength: 20,
    );

    if (newName == null || newName.isEmpty || newName == item.name || !context.mounted) return;
    final ok = await vm.renameAudio(item.audioId, newName);
    if (!context.mounted) return;
    if (ok) {
      context.showAppToast(message: s.recordingRenamed, type: AppToastType.success);
    }
  }

  Future<void> _confirmDelete(BuildContext context, FeederAudioViewModel vm, FeederAudioItemDto item) async {
    final s = S.of(context)!;
    final confirmed = await context.showAppDialog(
      title: s.deleteRecording,
      content: s.deleteRecordingConfirm(item.name),
      confirmText: s.delete,
      isDangerous: true,
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await vm.deleteAudio(item.audioId);
    if (!context.mounted) return;
    if (ok) {
      context.showAppToast(message: s.deleteSubmittedSyncing, type: AppToastType.info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<FeederAudioViewModel>();

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.callRecording,
        backgroundColor: AppColors.pageBg,
        foregroundColor: AppColors.textMain,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: vm.isLoading && vm.items.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => vm.loadAudios(silent: true),
                      child: vm.items.isEmpty
                          ? _buildEmptyState(s)
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                              itemCount: vm.items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (ctx, idx) => _buildAudioCard(ctx, s, vm, vm.items[idx]),
                            ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    vm.stopPlaying();
                    FeederAudioRecordSheet.show(context, vm);
                  },
                  icon: const Icon(Icons.mic_rounded, size: 20),
                  label: Text(s.recordNewAudio, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(S s) {
    return AppStatusView(
      icon: Icons.record_voice_over_outlined,
      iconSize: 52,
      iconColor: AppColors.textDisabled,
      title: s.noRecording,
      message: s.noRecordingSubtitle,
      scrollable: true,
    );
  }

  Widget _buildAudioCard(BuildContext context, S s, FeederAudioViewModel vm, FeederAudioItemDto item) {
    final bool isPlaying = vm.playingAudioId == item.audioId;

    return AppCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => vm.togglePlay(item),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isPlaying ? AppColors.primary : AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: isPlaying ? Colors.white : AppColors.primary,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.name.isNotEmpty ? item.name : s.unnamedRecording,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildSyncBadge(s, item),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.isSyncFailed && item.syncError != null && item.syncError!.isNotEmpty
                      ? '${item.formattedDuration} · ${item.syncError}'
                      : item.formattedDuration,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: item.isSyncFailed ? AppColors.dangerBright : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: AppColors.cardBg,
            icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.textMuted),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (val) {
              if (val == 'rename') {
                _showRenameDialog(context, vm, item);
              } else if (val == 'delete') {
                _confirmDelete(context, vm, item);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(s.rename)),
              PopupMenuItem(
                value: 'delete',
                child: Text(s.delete, style: const TextStyle(color: AppColors.dangerBright)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSyncBadge(S s, FeederAudioItemDto item) {
    if (item.isSyncing) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(8)),
        child: Text(
          s.syncing,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.warning),
        ),
      );
    }
    if (item.isSynced) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: AppColors.successBgSoft, borderRadius: BorderRadius.circular(8)),
        child: Text(
          s.synced,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.successDark),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        s.syncFailed,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.dangerBright),
      ),
    );
  }
}
