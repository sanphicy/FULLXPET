import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/models/country_dto.dart';
import 'package:fullxpet/common/services/region_service.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/locator.dart';

class CountryPickerSheet {
  static Future<CountryDto?> show(BuildContext context) async {
    final s = S.of(context)!;
    final regionService = locator<RegionService>();

    // 核心保护：若内存中为空，立即异步加载（本地缓存 0ms 读取）
    List<CountryDto> countries = regionService.countries;
    if (countries.isEmpty) {
      countries = await regionService.loadCountryList();
    }
    if (!context.mounted) return null;
    final selectedCountry = regionService.currentCountry;

    return AppBottomSheet.show<CountryDto>(
      context,
      maxHeightFactor: 0.65,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Text(
                s.selectCountry,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textMain),
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  final isSelected = selectedCountry?.countryCode == country.countryCode;
                  return ListTile(
                    title: Text(
                      country.name,
                      style: TextStyle(
                        color: isSelected ? AppColors.primary : AppColors.textMain,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: Text(country.phoneCountryCode, style: const TextStyle(color: AppColors.textHint)),
                    onTap: () => Navigator.pop(ctx, country),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
