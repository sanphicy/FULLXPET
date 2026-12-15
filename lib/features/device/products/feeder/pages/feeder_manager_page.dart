import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/shared/widgets/device_detail_app_bar.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/feeder_thing_model.dart';
import '../viewmodels/feeder_viewmodel.dart';
import '../widgets/agora_video_widget.dart';
import '../widgets/feeder_control_board.dart';

class FeederManagerPage extends StatelessWidget {
  final String deviceId;
  const FeederManagerPage({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return const _FeederManagerView();
  }
}

class _FeederManagerView extends StatefulWidget {
  const _FeederManagerView();

  @override
  State<_FeederManagerView> createState() => _FeederManagerViewState();
}

class _FeederManagerViewState extends State<_FeederManagerView> with RouteAware {
  PageRoute<dynamic>? _subscribedRoute;
  bool _isLivePaused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        AppRouter.feederRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      AppRouter.feederRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    if (_subscribedRoute != null) {
      AppRouter.feederRouteObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    super.dispose();
  }

  @override
  void didPushNext() {
    if (!_isLivePaused && mounted) {
      setState(() => _isLivePaused = true);
    }
  }

  @override
  void didPopNext() {
    if (!mounted) return;
    final vm = context.read<FeederViewModel>();
    if (vm.isOnline) {
      unawaited(vm.fetchLiveStreamInfo());
    }
    if (_isLivePaused) {
      setState(() => _isLivePaused = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<FeederViewModel>();

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: DeviceDetailAppBar(
        title: vm.deviceName,
        modelBadge: vm.modelBadge,
        subtitle: 'ID: ${vm.displayId}',
        onSettingTap: () {
          if (vm.deviceId.isNotEmpty) {
            context.push(AppRoutes.feederSettingPath(vm.deviceId));
          }
        },
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: ResponsiveFormContainer(
            maxWidth: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildMediaViewport(vm),
                const SizedBox(height: 14),
                _buildPushRodCard(context, s, vm),
                const SizedBox(height: 14),
                const FeederControlBoard(),
                const SizedBox(height: 14),
                _buildChildLockCard(s, vm),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaViewport(FeederViewModel vm) {
    return AppCard(
      borderRadius: 16,
      boxShadow: [
        BoxShadow(color: AppColors.shadow.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
      ],
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AgoraVideoWidget(
          isOnline: vm.isOnline,
          isPaused: _isLivePaused,
          liveInfo: vm.liveInfo,
          isLoading: vm.isLiveLoading,
          errorMsg: vm.liveErrorMsg,
          onRetry: () => vm.fetchLiveStreamInfo(),
        ),
      ),
    );
  }

  Widget _buildPushRodCard(BuildContext context, S s, FeederViewModel vm) {
    final bool isDispensed = vm.isDoorDispensed;
    final bool canManualControl = vm.currentMode == FeederMode.open;

    return AppCard(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.door_sliding_outlined, color: AppColors.primary, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.pushRod,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isDispensed ? AppColors.online : AppColors.textDisabled,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isDispensed ? s.pushedOut : s.retracted,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDispensed ? AppColors.online : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (canManualControl)
            Switch(value: isDispensed, activeThumbColor: AppColors.primary, onChanged: (_) => vm.toggleFeedSwitch())
          else
            GestureDetector(
              onTap: () {
                context.showAppToast(message: s.manualPushOnlyInOpenMode, type: AppToastType.info);
              },
              child: Opacity(
                opacity: 0.42,
                child: AbsorbPointer(
                  child: Switch(value: isDispensed, activeThumbColor: AppColors.primary, onChanged: (_) {}),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChildLockCard(S s, FeederViewModel vm) {
    return AppCard(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              vm.isChildLock ? Icons.lock_rounded : Icons.lock_open_rounded,
              color: AppColors.primary,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.childLockProtection,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  s.childLockSubtitle,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(value: vm.isChildLock, activeThumbColor: AppColors.primary, onChanged: (_) => vm.toggleChildLock()),
        ],
      ),
    );
  }
}
