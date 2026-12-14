import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import '../device_add_provider.dart';

class DeviceAddFilterSheet {
  static Future<void> show(BuildContext context, DeviceAddProvider provider) {
    return AppBottomSheet.show<void>(
      context,
      adjustForKeyboard: true,
      builder: (_) => _DeviceAddFilterSheetBody(provider: provider),
    );
  }
}

class _DeviceAddFilterSheetBody extends StatefulWidget {
  final DeviceAddProvider provider;

  const _DeviceAddFilterSheetBody({required this.provider});

  @override
  State<_DeviceAddFilterSheetBody> createState() => _DeviceAddFilterSheetBodyState();
}

class _DeviceAddFilterSheetBodyState extends State<_DeviceAddFilterSheetBody> {
  late bool _filterUnknown;
  late bool _autoFetchWifi;
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _filterUnknown = widget.provider.filterUnknown;
    _autoFetchWifi = widget.provider.autoFetchWifi;
    _nameCtrl = TextEditingController(text: widget.provider.filterName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.searchProvisionSettings,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 15),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              s.filterUnknownDevices,
              style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.textMain),
            ),
            subtitle: Text(s.filterUnknownSubtitle, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
            value: _filterUnknown,
            onChanged: (val) => setState(() => _filterUnknown = val),
            activeThumbColor: AppColors.primary,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              s.autoFetchWifi,
              style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.textMain),
            ),
            subtitle: Text(s.autoFetchWifiSubtitle, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
            value: _autoFetchWifi,
            onChanged: (val) => setState(() => _autoFetchWifi = val),
            activeThumbColor: AppColors.primary,
          ),
          const SizedBox(height: 15),
          Text(
            s.preciseFilter,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMain),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nameCtrl,
            style: const TextStyle(fontSize: 14, color: AppColors.textMain),
            decoration: InputDecoration(
              hintText: s.filterHint,
              hintStyle: const TextStyle(color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.inputBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              isDense: true,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              widget.provider.saveSettings(
                filterUnknown: _filterUnknown,
                filterName: _nameCtrl.text.trim(),
                autoFetchWifi: _autoFetchWifi,
              );
              Navigator.pop(context);
            },
            child: Text(
              s.saveAndRescan,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
