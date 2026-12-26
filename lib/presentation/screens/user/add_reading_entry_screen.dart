import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/cuz_sura_data.dart';
import '../../../data/models/reading_log.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/user_provider.dart';

/// Flexible reading entry: Juz / Surah / Page range + Repeat (x1-x10)
class AddReadingEntryScreen extends ConsumerStatefulWidget {
  const AddReadingEntryScreen({super.key});

  @override
  ConsumerState<AddReadingEntryScreen> createState() =>
      _AddReadingEntryScreenState();
}

class _AddReadingEntryScreenState extends ConsumerState<AddReadingEntryScreen> {
  /// 0: Cüz, 1: Sure, 2: Sayfa aralığı
  int _mode = 0;
  int? _selectedCuz;
  SuraInfo? _selectedSura;
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  int _repeatCount = 1;

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  int? get _effectivePageCount {
    switch (_mode) {
      case 0:
        if (_selectedCuz == null) return null;
        return cuzList.firstWhere((c) => c.number == _selectedCuz).pageCount;
      case 1:
        if (_selectedSura == null) return null;
        return _selectedSura!.pageCount;
      case 2:
        final start = int.tryParse(_startController.text);
        final end = int.tryParse(_endController.text);
        if (start == null || end == null) return null;
        if (start < 3 || end > AppConstants.totalQuranPages || start > end) {
          return null;
        }
        return end - start + 1;
      default:
        return null;
    }
  }

  Future<void> _submit() async {
    final pageCount = _effectivePageCount;
    if (pageCount == null || pageCount < 1) {
      return;
    }
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      return;
    }
    final houseId = user.houseId ?? '';
    await ref.read(readingNotifierProvider.notifier).addReadingEntry(
          userId: user.id,
          houseId: houseId,
          pageCount: pageCount,
          repeatCount: _repeatCount,
        );
    if (!mounted) return;
    final err = ref.read(readingNotifierProvider).error;
    if (err == null) {
      _resetSelection();
    }
  }

  void _resetSelection() {
    setState(() {
      _selectedCuz = null;
      _selectedSura = null;
      _startController.clear();
      _endController.clear();
      _repeatCount = 1;
    });
  }

  Future<void> _deleteEntry(ReadingLog log) async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null || log.userId != user.id) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Entry'),
        content: Text(
          'Are you sure you want to remove this entry? ${log.pageCount} pages × ${log.repeatCount} = ${log.points} points.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await ref.read(readingNotifierProvider.notifier).deleteReadingEntry(
            logId: log.id,
            userId: user.id,
          );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final readingState = ref.watch(readingNotifierProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;
    final pageCount = _effectivePageCount;
    final points = (pageCount ?? 0) * _repeatCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Reading'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: user == null
          ? const Center(child: Text('User not found'))
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Mode selection
                        Text(
                          'How do you want to enter?',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                                value: 0,
                                label: Text('Juz'),
                                icon: Icon(Icons.bookmark)),
                            ButtonSegment(
                                value: 1,
                                label: Text('Surah'),
                                icon: Icon(Icons.menu_book)),
                            ButtonSegment(
                                value: 2,
                                label: Text('Page range'),
                                icon: Icon(Icons.format_list_numbered)),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (s) =>
                              setState(() => _mode = s.first),
                          style: ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            padding: WidgetStateProperty.all(
                                const EdgeInsets.symmetric(vertical: 12)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Juz selection
                        if (_mode == 0) ...[
                          DropdownButtonFormField<int>(
                            value: _selectedCuz,
                            decoration: const InputDecoration(
                              labelText: 'Select Juz',
                              border: OutlineInputBorder(),
                            ),
                            items: cuzList.map((c) {
                              return DropdownMenuItem(
                                value: c.number,
                                child: Text(
                                    '${c.number}. Juz (${c.pageCount} pages)'),
                              );
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedCuz = v),
                          ),
                        ],
                        // Surah selection
                        if (_mode == 1) ...[
                          DropdownButtonFormField<SuraInfo>(
                            value: _selectedSura,
                            decoration: const InputDecoration(
                              labelText: 'Select Surah',
                              border: OutlineInputBorder(),
                            ),
                            items: suraList.map((s) {
                              return DropdownMenuItem(
                                value: s,
                                child: Text(
                                    '${s.number}. ${s.nameTr} (${s.pageCount} pages)'),
                              );
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedSura = v),
                          ),
                        ],
                        // Page range
                        if (_mode == 2) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _startController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Start (3-579)',
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _endController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'End (3-579)',
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),
                        // Repeat multiplier + Preview + Save
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Çarpan kutusu
                            SizedBox(
                              width: 72,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Repeat',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<int>(
                                        value: _repeatCount,
                                        isExpanded: true,
                                        items: List.generate(10, (i) => i + 1)
                                            .map((i) {
                                          return DropdownMenuItem(
                                            value: i,
                                            child: Text('x$i',
                                                style: GoogleFonts.cairo(
                                                    fontSize: 14)),
                                          );
                                        }).toList(),
                                        onChanged: (v) => setState(
                                            () => _repeatCount = v ?? 1),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (pageCount != null && pageCount > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        '$pageCount pages × $_repeatCount = $points points',
                                        style: GoogleFonts.cairo(
                                          fontSize: 14,
                                          color: AppColors.primaryGreen,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed: readingState.isLoading ||
                                              pageCount == null ||
                                              pageCount < 1
                                          ? null
                                          : _submit,
                                      icon: readingState.isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            )
                                          : const Icon(Icons.check, size: 20),
                                      label: Text(readingState.isLoading
                                          ? 'Kaydediliyor...'
                                          : 'Save'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.primaryGreen,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        if (readingState.error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            readingState.error!,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                // Son eklenen okumalar listesi
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Text(
                      'Added readings',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: _ReadingLogList(
                    userId: user.id,
                    onDelete: _deleteEntry,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
    );
  }
}

/// Kullanıcının okuma logları listesi (X ile kaldırma)
class _ReadingLogList extends ConsumerWidget {
  const _ReadingLogList({
    required this.userId,
    required this.onDelete,
  });

  final String userId;
  final void Function(ReadingLog) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(userReadingLogsProvider(userId));
    return logsAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (err, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Liste yüklenemedi: $err',
              style: GoogleFonts.cairo(color: AppColors.error)),
        ),
      ),
      data: (logs) {
        if (logs.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Henüz okuma kaydı yok. Yukarıdan ekleyebilirsiniz.',
                style: GoogleFonts.cairo(color: AppColors.textSecondary),
              ),
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final log = logs[index];
              final dateStr = DateFormat('d.M.y HH:mm').format(log.timestamp);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    '${log.pageCount} pages × ${log.repeatCount} = ${log.points} points',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    dateStr,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Remove entry',
                    onPressed: () => onDelete(log),
                    style: IconButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                  ),
                ),
              );
            },
            childCount: logs.length,
          ),
        );
      },
    );
  }
}
