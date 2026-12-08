import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../models/feeder_audio_dto.dart';
import '../viewmodels/feeder_audio_viewmodel.dart';
import '../widgets/feeder_audio_record_sheet.dart';

class FeederAudioPage extends StatelessWidget {
  const FeederAudioPage({super.key});

  static const Color _primary = Color(0xFF917CEE);
  static const Color _bg = Color(0xFFF9F9FC);
  static const Color _textMain = Color(0xFF333333);
  static const Color _textSub = Color(0xFF777777);

  Future<void> _showRenameDialog(BuildContext context, FeederAudioViewModel vm, FeederAudioItemDto item) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameAudioDialog(currentName: item.name),
    );

    if (newName == null || newName.isEmpty || newName == item.name || !context.mounted) return;
    final ok = await vm.renameAudio(item.audioId, newName);
    if (!context.mounted) return;
    if (ok) {
      context.showAppToast(message: S.of(context)!.recordingRenamed, type: AppToastType.success);
    }
  }

  Future<void> _confirmDelete(BuildContext context, FeederAudioViewModel vm, FeederAudioItemDto item) async {
    final s = S.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.deleteRecording, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: Text(
          s.deleteRecordingConfirm(item.name),
          style: const TextStyle(fontSize: 14, color: Color(0xFF555555), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel, style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              s.delete,
              style: const TextStyle(color: Color(0xFFFF5A5F), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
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
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        title: Text(
          s.callRecording,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _textMain),
        ),
        iconTheme: const IconThemeData(color: _textMain),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: vm.isLoading && vm.items.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: _primary))
                  : RefreshIndicator(
                      color: _primary,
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
                    backgroundColor: _primary,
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 120),
        Icon(Icons.record_voice_over_outlined, size: 52, color: Colors.grey.shade400),
        const SizedBox(height: 14),
        Text(
          s.noRecording,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textMain),
        ),
        const SizedBox(height: 6),
        Text(
          s.noRecordingSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: _textSub),
        ),
      ],
    );
  }

  Widget _buildAudioCard(BuildContext context, S s, FeederAudioViewModel vm, FeederAudioItemDto item) {
    final bool isPlaying = vm.playingAudioId == item.audioId;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: const Color(0xFF181828).withValues(alpha: 0.03), blurRadius: 14, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => vm.togglePlay(item),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: isPlaying ? _primary : const Color(0xFFF3F0FF), shape: BoxShape.circle),
              child: Icon(
                isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: isPlaying ? Colors.white : _primary,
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
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: _textMain),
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
                  style: TextStyle(fontSize: 12, color: item.isSyncFailed ? const Color(0xFFFF5A5F) : _textSub),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20, color: Color(0xFF9999A5)),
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
                child: Text(s.delete, style: const TextStyle(color: Color(0xFFFF5A5F))),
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
        decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(8)),
        child: Text(
          s.syncing,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFE68A00)),
        ),
      );
    }
    if (item.isSynced) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: const Color(0xFFEEF7E6), borderRadius: BorderRadius.circular(8)),
        child: Text(
          s.synced,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF6BA832)),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFFFECEC), borderRadius: BorderRadius.circular(8)),
      child: Text(
        s.syncFailed,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFFF5A5F)),
      ),
    );
  }
}

class _RenameAudioDialog extends StatefulWidget {
  final String currentName;
  const _RenameAudioDialog({required this.currentName});

  @override
  State<_RenameAudioDialog> createState() => _RenameAudioDialogState();
}

class _RenameAudioDialogState extends State<_RenameAudioDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(s.renameRecording, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 20,
        decoration: InputDecoration(
          hintText: s.enterNewRecordingName,
          counterText: '',
          filled: true,
          fillColor: const Color(0xFFF7F7FA),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel, style: const TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(
            s.save,
            style: const TextStyle(color: FeederAudioPage._primary, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
