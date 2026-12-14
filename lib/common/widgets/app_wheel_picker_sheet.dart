import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';

class AppWheelPickerSheet extends StatefulWidget {
  final String title;
  final List<String> items;
  final int initialIndex;
  final ValueChanged<int> onConfirm;

  const AppWheelPickerSheet({
    super.key,
    required this.title,
    required this.items,
    required this.initialIndex,
    required this.onConfirm,
  });

  /// 静态弹出方法：统一通过 AppBottomSheet 弹出
  static Future<void> show(
    BuildContext context, {
    required String title,
    required List<String> items,
    required int initialIndex,
    required ValueChanged<int> onConfirm,
  }) {
    return AppBottomSheet.show<void>(
      context,
      backgroundColor: AppColors.wheelSheetBg,
      builder: (_) => AppWheelPickerSheet(title: title, items: items, initialIndex: initialIndex, onConfirm: onConfirm),
    );
  }

  @override
  State<AppWheelPickerSheet> createState() => _AppWheelPickerSheetState();
}

class _AppWheelPickerSheetState extends State<AppWheelPickerSheet> {
  late FixedExtentScrollController _scrollController;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _scrollController = FixedExtentScrollController(initialItem: _selectedIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return SizedBox(
      height: 316.0,
      child: Column(
        children: [
          // 1. 标题栏
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          ),
          const Divider(height: 1, color: AppColors.dividerLight),

          // 2. 滚轮区域
          Expanded(
            child: CupertinoPicker(
              scrollController: _scrollController,
              itemExtent: 45.0,
              onSelectedItemChanged: (int index) {
                _selectedIndex = index;
              },
              children: widget.items.map((item) {
                return Center(
                  child: Text(item, style: const TextStyle(fontSize: 16, color: AppColors.textMain)),
                );
              }).toList(),
            ),
          ),

          // 3. 底部操作按钮栏
          Padding(
            padding: const EdgeInsets.only(left: 30.0, right: 30.0, bottom: 20.0, top: 10.0),
            child: Row(
              children: [
                // 取消按钮
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(s.cancel, style: const TextStyle(color: AppColors.textHint, fontSize: 15)),
                  ),
                ),
                const SizedBox(width: 15),

                // 确认按钮
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      widget.onConfirm(_selectedIndex);
                      Navigator.pop(context);
                    },
                    child: Text(
                      s.confirm,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
