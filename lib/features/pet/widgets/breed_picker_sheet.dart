import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_status_view.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/locator.dart';
import '../models/pet_dto.dart';
import '../repositories/pet_repository.dart';

class BreedPickerSheet extends StatefulWidget {
  final String petType;
  final String selectedBreedCode;

  const BreedPickerSheet({super.key, required this.petType, required this.selectedBreedCode});

  static Future<PetBreedDto?> show(BuildContext context, {required String petType, required String selectedBreedCode}) {
    return AppBottomSheet.show<PetBreedDto>(
      context,
      heightFactor: 0.72,
      adjustForKeyboard: true,
      builder: (_) => BreedPickerSheet(petType: petType, selectedBreedCode: selectedBreedCode),
    );
  }

  @override
  State<BreedPickerSheet> createState() => _BreedPickerSheetState();
}

class _BreedPickerSheetState extends State<BreedPickerSheet> {
  final PetRepository _petRepo = locator<PetRepository>();
  final TextEditingController _searchCtrl = TextEditingController();

  List<PetBreedDto> _allBreeds = const [];
  String _keyword = '';
  bool _isLoading = true;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _loadBreeds();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBreeds({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMsg = '';
    });
    try {
      final list = await _petRepo.getBreeds(petType: widget.petType, forceRefresh: forceRefresh);
      if (!mounted) return;
      setState(() {
        _allBreeds = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = ApiException.from(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final kw = _keyword.trim().toLowerCase();
    final filtered = kw.isEmpty
        ? _allBreeds
        : _allBreeds
              .where(
                (b) =>
                    b.breedName.toLowerCase().contains(kw) ||
                    b.breedCode.toLowerCase().contains(kw) ||
                    b.letterIndex.toLowerCase() == kw,
              )
              .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Text(
            widget.petType == 'dog' ? s.selectDogBreed : s.selectCatBreed,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _keyword = v),
            style: const TextStyle(fontSize: 14, color: AppColors.textMain),
            decoration: InputDecoration(
              hintText: s.searchBreed,
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
              prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textHint),
              suffixIcon: _keyword.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 16, color: AppColors.textHint),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _keyword = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.inputBg,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : _errorMsg.isNotEmpty
              ? AppStatusView(
                  icon: Icons.cloud_off_rounded,
                  iconSize: 44,
                  message: _errorMsg,
                  actionLabel: s.retry,
                  actionStyle: AppStatusActionStyle.text,
                  onAction: () => _loadBreeds(forceRefresh: true),
                )
              : filtered.isEmpty
              ? AppStatusView(icon: Icons.search_off_rounded, iconSize: 44, message: s.noBreedFound)
              : ListView.separated(
                  physics: const ClampingScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.divider),
                  itemBuilder: (_, index) {
                    final item = filtered[index];
                    final selected = item.breedCode == widget.selectedBreedCode;
                    return ListTile(
                      title: Text(
                        item.breedName.isNotEmpty ? item.breedName : item.breedCode,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          color: selected ? AppColors.primary : AppColors.textMain,
                        ),
                      ),
                      trailing: selected ? const Icon(Icons.check, color: AppColors.primary, size: 18) : null,
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
