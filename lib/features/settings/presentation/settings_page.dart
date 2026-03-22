import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart' as excel;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/storage/hive_service.dart';
import '../../dashboard/presentation/home_themes.dart';
import '../../categories/data/category_repository.dart';
import '../../establishments/data/establishment_repository.dart';
import '../../expenses/data/expense_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../keywords/data/keyword_repository.dart';
import '../../keywords/domain/keyword.dart';
import '../../limits/data/limit_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../../../shared/widgets/centered_modal.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.enableHaptics,
                  title: const Text('Haptics'),
                  subtitle: const Text('Feedback tátil nas ações'),
                  onChanged: (value) {
                    ref.read(settingsProvider.notifier).toggleHaptics(value);
                  },
                ),
                ListTile(
                  title: const Text('Símbolo da moeda'),
                  subtitle: Text(settings.currencySymbol),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                        final controller = TextEditingController(
                          text: settings.currencySymbol,
                        );
                    final result = await showCenteredModal<String>(
                      context: context,
                      title: 'Moeda',
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              labelText: 'Símbolo',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(),
                              child: const Text('Cancelar'),
                            ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => Navigator.of(context).pop(
                                    controller.text,
                                  ),
                              child: const Text('Salvar'),
                                ),
                            ),
                          ],
                          ),
                        ],
                      ),
                    );
                    if (result != null && result.trim().isNotEmpty) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateCurrency(result.trim());
                    }
                  },
                ),
                ExpansionTile(
                  title: const Text('Tema do app'),
                  subtitle: const Text('Escolha o template de cores'),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [
                    _ThemePicker(
                      selectedId: settings.homeThemeId,
                      onChanged: (id) =>
                          ref.read(settingsProvider.notifier).updateHomeTheme(id),
                          ),
                        ],
                      ),

              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Gerenciar dados',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Rendas'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/incomes'),
                ),
                ListTile(
                  title: const Text('Categorias'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/categories'),
                ),
                ListTile(
                  title: const Text('Estabelecimentos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/establishments'),
                ),
                ListTile(
                  title: const Text('Palavras chave'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showKeywordsDialog(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Importação',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Importar dados'),
              subtitle: const Text('Apenas XLSX completo.'),
              trailing: const Icon(Icons.file_upload_outlined),
              onTap: () => _showImportDialog(context, ref),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Exportação',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Exportar dados'),
              subtitle: const Text('Apenas XLSX completo.'),
              trailing: const Icon(Icons.file_download_outlined),
              onTap: () => _showExportDialog(context, ref),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Sobre',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Termos de uso'),
              subtitle: const Text('Leia as condições de uso do app.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/terms'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportDialog(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return showCenteredModal<void>(
                  context: context,
      title: 'Importar dados',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Você pode importar dados via XLSX:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '• XLSX: planilha completa com abas (rendas, gastos, limites, '
              'categorias, estabelecimentos, palavras-chave e configurações).',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _pickImportFile(
                context,
                ref,
                allowedExtensions: const ['xlsx'],
              ),
              icon: const Icon(Icons.grid_on_outlined),
              label: const Text('Enviar XLSX'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _downloadTemplate(context),
              icon: const Icon(Icons.download_outlined),
              label: const Text('Planilha modelo'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showExportDialog(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return showCenteredModal<void>(
      context: context,
      title: 'Exportar dados',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Você pode exportar seus dados em XLSX:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '• XLSX: planilha completa com abas.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _exportXlsx(context, ref),
              icon: const Icon(Icons.grid_on_outlined),
              label: const Text('Exportar XLSX'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showKeywordsDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    return showCenteredModal<void>(
      context: context,
      title: 'Palavras chave',
      child: Consumer(
        builder: (context, ref, _) {
          final keywords = ref.watch(keywordsProvider);
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) return;
                    ref.read(keywordsProvider.notifier).add(name);
                    controller.clear();
                  },
                  child: const Text('Adicionar palavra-chave'),
                ),
                const SizedBox(height: 16),
                if (keywords.isEmpty)
                  Text(
                    'Nenhuma palavra-chave cadastrada.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  ...keywords.map(
                    (keyword) => ListTile(
                      title: Text(keyword.name),
                      onTap: () => _showEditKeywordDialog(context, ref, keyword),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _showEditKeywordDialog(context, ref, keyword),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                _tryRemoveKeyword(context, ref, keyword),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showEditKeywordDialog(
    BuildContext context,
    WidgetRef ref,
    Keyword keyword,
  ) async {
    final controller = TextEditingController(text: keyword.name);
    final updatedName = await showCenteredModal<String>(
      context: context,
      title: 'Editar palavra-chave',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(controller.text),
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final trimmed = updatedName?.trim() ?? '';
    if (trimmed.isEmpty) return;
    ref.read(keywordsProvider.notifier).update(
          keyword.copyWith(name: trimmed),
        );
  }

  void _tryRemoveKeyword(
    BuildContext context,
    WidgetRef ref,
    Keyword keyword,
  ) {
    final expenses = ref.read(expensesProvider);
    final inExpenses =
        expenses.any((item) => item.keywordIds.contains(keyword.id));
    final establishments = ref.read(establishmentsProvider);
    final inEstablishments =
        establishments.any((item) => item.keywordIds.contains(keyword.id));
    if (inExpenses || inEstablishments) {
      _showUserError(
        context,
        'Não é possível deletar: essa palavra-chave está em uso em gastos ou '
        'estabelecimentos.',
      );
      return;
    }
    ref.read(keywordsProvider.notifier).remove(keyword.id);
  }

  Future<void> _pickImportFile(
    BuildContext context,
    WidgetRef ref, {
    required List<String> allowedExtensions,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      if (file.size == 0) {
        _showUserError(context, 'O arquivo está vazio.');
        return;
      }
      final fileName = file.name;
      final extension = file.extension?.toLowerCase() ?? '';
      if (!allowedExtensions.contains(extension)) {
        _showUserError(
          context,
          'Formato inválido. Envie um arquivo ${allowedExtensions.join(' ou ')}.',
        );
        return;
      }
      final bytes = file.bytes;
      final path = file.path;
      if (bytes == null && path == null) {
        _showUserError(
          context,
          'Não foi possível acessar o arquivo selecionado.',
        );
        return;
      }
      final confirmed = await _confirmImportOverride(context);
      if (!confirmed) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      final success = await _showImportProgress(
        context,
        (update) async {
          if (extension == 'xlsx') {
            await _importXlsx(
              context,
              ref,
              bytes: bytes,
              path: path,
              update: update,
            );
            return;
          }
          throw const FormatException('Formato não suportado.');
        },
      );
      if (!success || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Arquivo selecionado: $fileName. '
            'Importação concluída.',
          ),
        ),
      );
    } catch (error) {
      _showUserError(context, _friendlyImportError(error));
    }
  }

  Future<bool> _confirmImportOverride(BuildContext context) async {
    final result = await showCenteredModal<bool>(
      context: context,
      title: 'Substituir dados atuais?',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Os dados atuais serão sobrepostos pelos novos dados importados.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Essa ação não pode ser desfeita.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancelar'),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Importar'),
                ),
              ),
            ],
                      ),
                    ],
                  ),
                );
    return result ?? false;
  }

  Future<bool> _showImportProgress(
    BuildContext context,
    Future<void> Function(void Function(double, String) update) task,
  ) async {
    double progress = 0;
    String status = 'Preparando importação...';
    final completer = Completer<StateSetter>();
    var dialogMounted = true;
    BuildContext? dialogContext;
    final dialogFuture = showCenteredModal<void>(
      context: context,
      title: 'Importando dados',
      barrierDismissible: true,
      child: StatefulBuilder(
        builder: (context, setState) {
          if (!completer.isCompleted) {
            completer.complete(setState);
          }
          dialogContext = context;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 12),
              Text('${(progress * 100).toStringAsFixed(0)}%'),
              const SizedBox(height: 8),
              Text(status),
            ],
          );
        },
      ),
    );
    dialogFuture.whenComplete(() {
      dialogMounted = false;
    });
    final dialogSetState = await completer.future;
    void update(double value, String message) {
      progress = value.clamp(0, 1);
      status = message;
      if (!context.mounted || !dialogMounted) return;
      dialogSetState(() {});
    }
    var success = true;
    try {
      await task(update);
      update(1, 'Finalizando...');
      await Future.delayed(const Duration(milliseconds: 150));
    } catch (error) {
      success = false;
      _showUserError(context, _friendlyImportError(error));
    }
    if (dialogContext != null && Navigator.of(dialogContext!).canPop()) {
      Navigator.of(dialogContext!).pop();
    }
    await dialogFuture;
    return success;
  }

  Future<void> _importXlsx(
    BuildContext context,
    WidgetRef ref, {
    required void Function(double, String) update,
    Uint8List? bytes,
    String? path,
  }) async {
    update(0.1, 'Lendo XLSX...');
    final data = await _readFileAsBytes(bytes: bytes, path: path);
    final workbook = excel.Excel.decodeBytes(data);
    update(0.2, 'Processando planilha...');
    if (workbook.tables.isEmpty) {
      throw const FormatException('Planilha XLSX sem abas.');
    }
    
    // Log de todas as tabelas encontradas no arquivo
    final allTableNames = workbook.tables.keys.toList();
    debugPrint('[IMPORTAÇÃO] 📋 Tabelas encontradas no arquivo (${allTableNames.length}): ${allTableNames.join(', ')}');
    
    final tables = {
      for (final entry in workbook.tables.entries)
        entry.key.toLowerCase(): entry.value
    };
    final incomesSheet = tables['rendas'];
    final expensesSheet = tables['gastos'];
    final categoriesSheet = tables['categorias'];
    final establishmentsSheet = tables['estabelecimentos'];
    final keywordsSheet = tables['palavras-chave'] ?? tables['palavras chave'];
    final limitsSheet = tables['limites'];
    final settingsSheet = tables['configuracoes'];

    if (categoriesSheet == null &&
        incomesSheet == null &&
        expensesSheet == null &&
        establishmentsSheet == null &&
        keywordsSheet == null &&
        limitsSheet == null &&
        settingsSheet == null) {
      throw const FormatException(
        'Não encontrei abas válidas (rendas, gastos, categorias, '
        'estabelecimentos, palavras-chave, limites ou configuracoes).',
      );
    }
    update(0.25, 'Limpando base atual...');
    await _resetDatabase(ref);
    if (keywordsSheet != null) {
      update(0.3, 'Importando palavras-chave...');
      try {
        final rows = _sheetRows(keywordsSheet);
        final count = await _applyKeywordsRows(
          ref,
          _sheetHeader(keywordsSheet),
          rows,
        );
        debugPrint('[IMPORTAÇÃO] ✅ Palavras-chave: $count registro(s) importado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao importar palavras-chave: $e');
        rethrow;
      }
    }
    if (categoriesSheet != null) {
      update(0.35, 'Importando categorias...');
      try {
        final rows = _sheetRows(categoriesSheet);
        final count = await _applyCategoriesRows(
          context,
          ref,
          _sheetHeader(categoriesSheet),
          rows,
        );
        debugPrint('[IMPORTAÇÃO] ✅ Categorias: $count registro(s) importado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao importar categorias: $e');
        rethrow;
      }
    }
    if (incomesSheet != null) {
      update(0.45, 'Importando rendas...');
      try {
        final rows = _sheetRows(incomesSheet);
        final count = await _applyIncomesRows(
          ref,
          _sheetHeader(incomesSheet),
          rows,
        );
        debugPrint('[IMPORTAÇÃO] ✅ Rendas: $count registro(s) importado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao importar rendas: $e');
        rethrow;
      }
    }
    if (establishmentsSheet != null) {
      update(0.55, 'Importando estabelecimentos...');
      try {
        final rows = _sheetRows(establishmentsSheet);
        final count = await _applyEstablishmentsRows(
          ref,
          _sheetHeader(establishmentsSheet),
          rows,
        );
        debugPrint('[IMPORTAÇÃO] ✅ Estabelecimentos: $count registro(s) importado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao importar estabelecimentos: $e');
        rethrow;
      }
    }
    if (limitsSheet != null) {
      update(0.7, 'Importando limites...');
      try {
        final rows = _sheetRows(limitsSheet);
        final count = await _applyLimitsRows(
          context,
          ref,
          _sheetHeader(limitsSheet),
          rows,
        );
        debugPrint('[IMPORTAÇÃO] ✅ Limites: $count registro(s) importado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao importar limites: $e');
        rethrow;
      }
    }
    if (expensesSheet != null) {
      update(0.85, 'Importando gastos...');
      try {
        final rows = _sheetRows(expensesSheet);
        final count = await _applyExpensesRows(
          context,
          ref,
          _sheetHeader(expensesSheet),
          rows,
          update,
        );
        debugPrint('[IMPORTAÇÃO] ✅ Gastos: $count registro(s) importado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao importar gastos: $e');
        rethrow;
      }
    }
    if (settingsSheet != null) {
      update(0.95, 'Aplicando configurações...');
      try {
        final rows = _sheetRows(settingsSheet);
        final count = _applySettingsRows(ref, _sheetHeader(settingsSheet), rows);
        debugPrint('[IMPORTAÇÃO] ✅ Configurações: $count registro(s) aplicado(s)');
      } catch (e) {
        debugPrint('[IMPORTAÇÃO] ❌ Erro ao aplicar configurações: $e');
        rethrow;
      }
    }
  }

  Future<void> _resetDatabase(WidgetRef ref) async {
    final hasOnboarded = ref.read(settingsProvider).hasOnboarded;
    await HiveService.clearAll();
    ref.invalidate(settingsProvider);
    ref.invalidate(incomesProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(establishmentsProvider);
    ref.invalidate(limitsProvider);
    ref.invalidate(expensesProvider);
    ref.invalidate(keywordsProvider);
    if (hasOnboarded) {
      ref.read(settingsProvider.notifier).setOnboarded(true);
    }
  }

  Future<Uint8List> _readFileAsBytes({
    Uint8List? bytes,
    String? path,
  }) async {
    try {
      if (bytes != null) return bytes;
      if (path == null) {
        throw const FormatException('Arquivo inválido.');
      }
      return File(path).readAsBytes();
    } catch (_) {
      throw const FormatException('Não foi possível ler o arquivo.');
    }
  }

  List<String> _sheetHeader(excel.Sheet sheet) {
    if (sheet.rows.isEmpty) return const [];
    return sheet.rows.first.map((cell) => _cellText(cell)).toList();
  }

  List<List<String>> _sheetRows(excel.Sheet sheet) {
    if (sheet.rows.length <= 1) return const [];
    return [
      for (final row in sheet.rows.skip(1))
        row.map((cell) => _cellText(cell)).toList()
    ];
  }

  String _cellText(excel.Data? cell) {
    final value = cell?.value;
    if (value == null) return '';
    return value.toString().trim();
  }

  String _normalize(String value) => value.trim().toLowerCase();

  String _normalizeRuleLabel(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('ú', 'u')
        .replaceAll('º', '')
        .replaceAll('°', '')
        .replaceAll('ª', '');
  }

  String _importResetRule(String raw) {
    final normalized = _normalizeRuleLabel(raw);
    if (normalized.isEmpty) return 'custom';
    return switch (normalized) {
      'custom' || 'personalizado' => 'custom',
      'firstbusiness' || '1 dia util' || 'primeiro dia util' => 'firstBusiness',
      'fifthbusiness' || '5 dia util' || 'quinto dia util' => 'fifthBusiness',
      _ => raw.trim(),
    };
  }

  String _exportResetRuleLabel(String rule) {
    return switch (rule) {
      'firstBusiness' => '1º dia útil',
      'fifthBusiness' => '5º dia útil',
      'custom' => 'Personalizado',
      _ => rule,
    };
  }

  int _businessDayForMonth(int year, int month, int ordinal) {
    var day = 1;
    var count = 0;
    while (day <= 31) {
      final date = DateTime(year, month, day);
      if (date.month != month) break;
      final isBusiness =
          date.weekday != DateTime.saturday && date.weekday != DateTime.sunday;
      if (isBusiness) {
        count += 1;
        if (count == ordinal) return day;
      }
      day += 1;
    }
    return 1;
  }

  String _importLimitPeriod(String raw) {
    final normalized = _normalizeRuleLabel(raw);
    if (normalized.isEmpty) return 'Mensal';
    return switch (normalized) {
      'mensal' || 'monthly' => 'Mensal',
      'semanal' || 'weekly' => 'Semanal',
      'personalizado' || 'custom' => 'Personalizado',
      _ => raw.trim(),
    };
  }

  String _exportLimitPeriod(String raw) {
    final normalized = _normalizeRuleLabel(raw);
    return switch (normalized) {
      'mensal' || 'monthly' => 'Mensal',
      'semanal' || 'weekly' => 'Semanal',
      'personalizado' || 'custom' => 'Personalizado',
      _ => raw,
    };
  }

  int _parseWeekday(String raw) {
    final normalized = _normalizeRuleLabel(raw);
    if (normalized.isEmpty) return DateTime.monday;
    final asNumber = int.tryParse(normalized);
    if (asNumber != null && asNumber >= 1 && asNumber <= 7) {
      return asNumber;
    }
    return switch (normalized) {
      'seg' || 'segunda' || 'segunda-feira' => DateTime.monday,
      'ter' || 'terca' || 'terça' || 'terca-feira' || 'terça-feira' =>
        DateTime.tuesday,
      'qua' || 'quarta' || 'quarta-feira' => DateTime.wednesday,
      'qui' || 'quinta' || 'quinta-feira' => DateTime.thursday,
      'sex' || 'sexta' || 'sexta-feira' => DateTime.friday,
      'sab' || 'sabado' || 'sábado' || 'sabado-feira' || 'sábado-feira' =>
        DateTime.saturday,
      'dom' || 'domingo' => DateTime.sunday,
      _ => DateTime.monday,
    };
  }

  Map<String, int> _headerMap(List<String> header) {
    final result = <String, int>{};
    for (var i = 0; i < header.length; i += 1) {
      result[_normalize(header[i])] = i;
    }
    return result;
  }

  Future<int> _applyKeywordsRows(
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
  ) async {
    final map = _headerMap(header);
    final nameIndex = map['nome'];
    if (nameIndex == null) return 0;
    final keywords = ref.read(keywordsProvider);
    final existing = {
      for (final keyword in keywords) _normalize(keyword.name): keyword
    };
    var count = 0;
    for (final row in rows) {
      if (_isCommentRow(row)) continue;
      if (row.length <= nameIndex) continue;
      final name = row[nameIndex].trim();
      if (name.isEmpty) continue;
      if (existing.containsKey(_normalize(name))) continue;
      final created = ref.read(keywordsProvider.notifier).add(name);
      existing[_normalize(created.name)] = created;
      count++;
    }
    return count;
  }

  Future<int> _applyCategoriesRows(
    BuildContext context,
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
  ) async {
    final map = _headerMap(header);
    final nameIndex = map['nome'];
    if (nameIndex == null) return 0;
    final colorIndex = map['cor_hex'];
    final categories = ref.read(categoriesProvider);
    final existing = {
      for (final category in categories) _normalize(category.name): category
    };
    final fallbackColor = Theme.of(context).colorScheme.primary.value;
    var count = 0;
    for (final row in rows) {
      if (_isCommentRow(row)) continue;
      if (row.length <= nameIndex) continue;
      final name = row[nameIndex].trim();
      if (name.isEmpty) continue;
      if (existing.containsKey(_normalize(name))) continue;
      final color = colorIndex != null && row.length > colorIndex
          ? _parseHexColor(row[colorIndex], fallbackColor)
          : fallbackColor;
      final created = ref.read(categoriesProvider.notifier).add(
            name: name,
            color: Color(color),
          );
      existing[_normalize(created.name)] = created;
      count++;
    }
    return count;
  }

  Future<int> _applyIncomesRows(
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
  ) async {
    final map = _headerMap(header);
    final nameIndex = map['nome'];
    final amountIndex = map['valor'];
    if (nameIndex == null || amountIndex == null) return 0;
    final resetDayIndex = map['dia_reset'];
    final resetRuleIndex = map['regra_reset'];
    final incomes = ref.read(incomesProvider);
    final existing = {
      for (final income in incomes) _normalize(income.name): income
    };
    var count = 0;
    for (final row in rows) {
      if (_isCommentRow(row)) continue;
      if (row.length <= nameIndex || row.length <= amountIndex) continue;
      final name = row[nameIndex].trim();
      if (name.isEmpty) continue;
      if (existing.containsKey(_normalize(name))) continue;
      final amount = _parseCurrency(row[amountIndex]);
      final resetRule = _importResetRule(
        resetRuleIndex != null && row.length > resetRuleIndex
            ? row[resetRuleIndex]
            : 'custom',
      );
      // Se a regra é de dia útil, calcula o dia do mês atual
      // Caso contrário, usa o valor da coluna dia_reset
      final resetDay = resetRule == 'firstBusiness' || resetRule == 'fifthBusiness'
          ? _businessDayForMonth(
              DateTime.now().year,
              DateTime.now().month,
              resetRule == 'firstBusiness' ? 1 : 5,
            )
          : (resetDayIndex != null && row.length > resetDayIndex
              ? int.tryParse(row[resetDayIndex]) ?? 1
              : 1);
      final created = ref.read(incomesProvider.notifier).add(
            name: name,
            amount: amount,
            resetDay: resetDay,
            resetRule: resetRule,
          );
      existing[_normalize(created.name)] = created;
      count++;
    }
    return count;
  }

  Future<int> _applyEstablishmentsRows(
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
  ) async {
    final map = _headerMap(header);
    final nameIndex = map['nome'];
    if (nameIndex == null) return 0;
    final categoryIndex = map['categoria'];
    final keywordsIndex = map['palavras_chave'];
    final categories = ref.read(categoriesProvider);
    final categoryByName = {
      for (final category in categories) _normalize(category.name): category.id
    };
    final keywordByName = {
      for (final keyword in ref.read(keywordsProvider))
        _normalize(keyword.name): keyword.id
    };
    final establishments = ref.read(establishmentsProvider);
    final existing = {
      for (final establishment in establishments)
        _normalize(establishment.name): establishment
    };
    var count = 0;
    for (final row in rows) {
      if (_isCommentRow(row)) continue;
      if (row.length <= nameIndex) continue;
      final name = row[nameIndex].trim();
      if (name.isEmpty) continue;
      if (existing.containsKey(_normalize(name))) continue;
      String? categoryId;
      if (categoryIndex != null && row.length > categoryIndex) {
        categoryId = categoryByName[_normalize(row[categoryIndex])];
      }
      categoryId ??= categories.isNotEmpty ? categories.first.id : null;
      if (categoryId == null) continue;
      final keywordIds = keywordsIndex != null && row.length > keywordsIndex
          ? _keywordIdsFromCell(ref, keywordByName, row[keywordsIndex])
          : const <String>[];
      final created = ref.read(establishmentsProvider.notifier).add(
            name: name,
            categoryId: categoryId,
            keywordIds: keywordIds,
          );
      existing[_normalize(created.name)] = created;
      count++;
    }
    return count;
  }

  Future<int> _applyLimitsRows(
    BuildContext context,
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
  ) async {
    final map = _headerMap(header);
    final amountIndex = map['valor'];
    if (amountIndex == null) return 0;
    final typeIndex = map['tipo'];
    final weekdayIndex = map['dia_semana_reset'];
    final intervalIndex = map['intervalo_dias'];
    final startIndex = map['data_inicio'];
    final recurringIndex = map['recorrente'];
    final categoryIndex = map['categoria'];
    final incomeIndex = map['renda'];
    final resetOnIncomeIndex = map['resetar_na_data_da_renda'];
    final incomes = ref.read(incomesProvider);
    final incomeByName = {
      for (final income in incomes) _normalize(income.name): income.id
    };
    final categories = ref.read(categoriesProvider);
    final categoryByName = {
      for (final category in categories) _normalize(category.name): category.id
    };
    final fallbackIncome = ref.read(settingsProvider).selectedIncomeId ??
        (incomes.isNotEmpty ? incomes.first.id : null);
    var count = 0;
    for (final row in rows) {
      if (_isCommentRow(row)) continue;
      if (row.length <= amountIndex) continue;
      final amount = _parseCurrency(row[amountIndex]);
      if (amount <= 0) continue;
      final period = _importLimitPeriod(
        typeIndex != null && row.length > typeIndex ? row[typeIndex] : 'Mensal',
      );
      final startAt = startIndex != null && row.length > startIndex
          ? (_parseDate(row[startIndex]) ?? DateTime.now())
          : DateTime.now();
      final resetWeekday = period == 'Semanal'
          ? _parseWeekday(
              weekdayIndex != null && row.length > weekdayIndex
                  ? row[weekdayIndex]
                  : '',
            )
          : null;
      final intervalDays = period == 'Personalizado'
          ? int.tryParse(
                  intervalIndex != null && row.length > intervalIndex
                      ? row[intervalIndex]
                      : '',
                ) ??
              1
          : null;
      final isRecurring = recurringIndex != null && row.length > recurringIndex
          ? _parseBool(row[recurringIndex])
          : true;
      final resetOnIncomeDate =
          resetOnIncomeIndex != null && row.length > resetOnIncomeIndex
              ? _parseBool(row[resetOnIncomeIndex])
              : (period == 'Mensal');
      String? categoryId;
      if (categoryIndex != null && row.length > categoryIndex) {
        categoryId = categoryByName[_normalize(row[categoryIndex])];
      }
      String? incomeId;
      if (incomeIndex != null && row.length > incomeIndex) {
        incomeId = incomeByName[_normalize(row[incomeIndex])];
      }
      incomeId ??= fallbackIncome;
      if (incomeId == null) continue;
      ref.read(limitsProvider.notifier).add(
            incomeId: incomeId,
            amount: amount,
            period: period.isEmpty ? 'Mensal' : period,
            categoryId: categoryId,
            color: Theme.of(context).colorScheme.primary.value,
            isRecurring: isRecurring,
            startAt: startAt,
            resetOnIncomeDate: resetOnIncomeDate,
            resetWeekday: resetWeekday,
            intervalDays: intervalDays,
          );
      count++;
    }
    return count;
  }

  Future<int> _applyExpensesRows(
    BuildContext context,
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
    void Function(double, String) update,
  ) async {
    final map = _headerMap(header);
    final dateIndex = map['data'];
    final amountIndex = map['valor'];
    final categoryIndex = map['categoria'];
    final incomeIndex = map['renda'];
    if (dateIndex == null || amountIndex == null || categoryIndex == null) {
      return 0;
    }
    final noteIndex = map['notas'];
    final establishmentIndex = map['estabelecimento'];
    final recurringIndex = map['recorrente'];
    final useIncomeDateIndex = map['usar_data_da_renda_para_recorrencia'];
    final keywordsIndex = map['palavras_chave'];
    final incomes = ref.read(incomesProvider);
    final categories = ref.read(categoriesProvider);
    final establishments = ref.read(establishmentsProvider);
    final keywords = ref.read(keywordsProvider);
    final incomeByName = {
      for (final income in incomes) _normalize(income.name): income.id
    };
    final categoryByName = {
      for (final category in categories) _normalize(category.name): category.id
    };
    final establishmentByName = {
      for (final establishment in establishments)
        _normalize(establishment.name): establishment.id
    };
    final keywordByName = {
      for (final keyword in keywords) _normalize(keyword.name): keyword.id
    };
    final fallbackIncome = ref.read(settingsProvider).selectedIncomeId ??
        (incomes.isNotEmpty ? incomes.first.id : null);
    final fallbackColor = Theme.of(context).colorScheme.primary;
    var processed = 0;
    var count = 0;
    for (final row in rows) {
      if (_isCommentRow(row)) continue;
      processed += 1;
      if (row.length <= amountIndex || row.length <= dateIndex) continue;
      final amount = _parseCurrency(row[amountIndex]);
      if (amount <= 0) continue;
      final date = _parseDate(row[dateIndex]);
      if (date == null) continue; // Pula se a data não for válida ou estiver vazia
      final categoryName = row.length > categoryIndex ? row[categoryIndex] : '';
      if (categoryName.trim().isEmpty) continue;
      var categoryId = categoryByName[_normalize(categoryName)];
      if (categoryId == null) {
        final created = ref.read(categoriesProvider.notifier).add(
              name: categoryName.trim(),
              color: fallbackColor,
            );
        categoryId = created.id;
        categoryByName[_normalize(created.name)] = created.id;
      }
      String? incomeId;
      if (incomeIndex != null && row.length > incomeIndex) {
        incomeId = incomeByName[_normalize(row[incomeIndex])];
      }
      incomeId ??= fallbackIncome;
      if (incomeId == null) continue;
      String? establishmentId;
      if (establishmentIndex != null && row.length > establishmentIndex) {
        final name = row[establishmentIndex].trim();
        if (name.isNotEmpty) {
          establishmentId = establishmentByName[_normalize(name)];
          establishmentId ??= ref.read(establishmentsProvider.notifier).add(
                name: name,
                categoryId: categoryId,
              ).id;
          establishmentByName[_normalize(name)] = establishmentId;
        }
      }
      final keywordIds = keywordsIndex != null && row.length > keywordsIndex
          ? _keywordIdsFromCell(ref, keywordByName, row[keywordsIndex])
          : const <String>[];
      final note = noteIndex != null && row.length > noteIndex
          ? row[noteIndex].trim()
          : null;
      final isRecurring = recurringIndex != null && row.length > recurringIndex
          ? _parseBool(row[recurringIndex])
          : false;
      final useIncomeDateForRecurrence =
          useIncomeDateIndex != null && row.length > useIncomeDateIndex
              ? _parseBool(row[useIncomeDateIndex])
              : false;
      ref.read(expensesProvider.notifier).add(
            incomeId: incomeId,
            categoryId: categoryId,
            amount: amount,
            establishmentId: establishmentId,
            keywordIds: keywordIds,
            note: note?.isEmpty == true ? null : note,
            date: date,
            isRecurring: isRecurring,
            useIncomeDateForRecurrence: useIncomeDateForRecurrence,
          );
      count++;
      if (processed % 20 == 0) {
        update(0.85, 'Importando gastos ($processed)...');
      }
    }
    return count;
  }

  int _applySettingsRows(
    WidgetRef ref,
    List<String> header,
    List<List<String>> rows,
  ) {
    final map = _headerMap(header);
    final currencyIndex = map['moeda_simbolo'];
    if (currencyIndex == null || rows.isEmpty) return 0;
    final row = rows.firstWhere(
      (row) => !_isCommentRow(row),
      orElse: () => const <String>[],
    );
    if (row.isEmpty) return 0;
    final value = row.length > currencyIndex
        ? row[currencyIndex].trim()
        : '';
    if (value.isEmpty) return 0;
    ref.read(settingsProvider.notifier).updateCurrency(value);
    return 1;
  }

  double _parseCurrency(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 0.0;
    
    // Tenta primeiro como número simples (formato Excel): 500.20, 1000.20
    final simpleNumber = double.tryParse(trimmed);
    if (simpleNumber != null) return simpleNumber;
    
    // Formato brasileiro: 1.000,00 ou 28,00
    // Remove pontos (separadores de milhar) e substitui vírgula por ponto
    final normalized = trimmed.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  String _formatCurrency(double value) {
    // Formata no formato brasileiro: 1.000,00 ou 28,00
    final parts = value.toStringAsFixed(2).split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];
    
    // Adiciona separadores de milhar
    final buffer = StringBuffer();
    for (var i = 0; i < integerPart.length; i++) {
      if (i > 0 && (integerPart.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(integerPart[i]);
    }
    
    return '${buffer.toString()},$decimalPart';
  }

  DateTime? _parseDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null; // Retorna null se vazio, não usa data atual
    
    // Tenta primeiro o formato ISO 8601: 2025-02-12T00:00:00.000Z
    try {
      return DateTime.parse(trimmed);
    } catch (_) {
      // Continua para tentar outros formatos
    }
    
    // Formato dd/MM/yyyy (exemplo: 06/02/2026)
    final normalized = trimmed.replaceAll('.', '/');
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(normalized);
    } catch (_) {
      // Se não conseguir parsear em nenhum formato, retorna null
      return null;
    }
  }

  bool _parseBool(String raw) {
    final value = raw.trim().toLowerCase();
    return value == 'true' || value == '1' || value == 'sim' || value == 'yes';
  }

  int _parseHexColor(String raw, int fallback) {
    final value = raw.trim();
    if (value.isEmpty) return fallback;
    final hex = value.replaceAll('#', '');
    if (hex.length == 6) {
      return int.parse('FF$hex', radix: 16);
    }
    if (hex.length == 8) {
      return int.parse(hex, radix: 16);
    }
    return fallback;
  }

  bool _isCommentRow(List<String> row) {
    if (row.isEmpty) return true;
    final first = row.first.trim();
    if (first.isEmpty) return true;
    final lower = first.toLowerCase();
    return lower.startsWith('#') || lower.startsWith('formato');
  }

  Future<void> _exportXlsx(BuildContext context, WidgetRef ref) async {
    final expenses = ref.read(expensesProvider);
    final incomes = ref.read(incomesProvider);
    final categories = ref.read(categoriesProvider);
    final establishments = ref.read(establishmentsProvider);
    final keywords = ref.read(keywordsProvider);
    final limits = ref.read(limitsProvider);
    final settings = ref.read(settingsProvider);
    final incomeNames = {
      for (final income in incomes) income.id: income.name,
    };
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };
    final establishmentNames = {
      for (final establishment in establishments)
        establishment.id: establishment.name,
    };
    final keywordNames = {
      for (final keyword in keywords) keyword.id: keyword.name,
    };
    final formatter = DateFormat('dd/MM/yyyy');
    try {
      final data = await rootBundle.load('assets/templates/modelo_finas.xlsx');
      final workbook = excel.Excel.decodeBytes(
        data.buffer.asUint8List(),
      );
      final sheets = workbook.tables;
      final incomesSheet = sheets['Rendas'];
      final expensesSheet = sheets['Gastos'];
      final categoriesSheet = sheets['Categorias'];
      final establishmentsSheet = sheets['Estabelecimentos'];
      final keywordsSheet = sheets['Palavras-chave'];
      final limitsSheet = sheets['Limites'];
      final settingsSheet = sheets['Configuracoes'];

      if (incomesSheet == null ||
          expensesSheet == null ||
          categoriesSheet == null ||
          establishmentsSheet == null ||
          keywordsSheet == null ||
          limitsSheet == null ||
          settingsSheet == null) {
        throw const FormatException(
          'Planilha modelo inválida. Verifique o arquivo modelo_finas.xlsx.',
        );
      }

      _fillTemplateSheet(
        incomesSheet,
        [
          for (final income in incomes)
            [
              income.name,
              _formatCurrency(income.amount),
              income.resetDay.toString(),
              _exportResetRuleLabel(income.resetRule),
              '',
            ],
        ],
      );
      _fillTemplateSheet(
        expensesSheet,
        [
          for (final expense in expenses)
            [
              formatter.format(expense.date),
              _formatCurrency(expense.amount),
              categoryNames[expense.categoryId] ?? '',
              expense.establishmentId != null
                  ? (establishmentNames[expense.establishmentId!] ?? '')
                  : '',
              incomeNames[expense.incomeId] ?? '',
              expense.note ?? '',
              expense.isRecurring ? 'sim' : 'nao',
              expense.useIncomeDateForRecurrence ? 'sim' : 'nao',
              _keywordsLabel(expense.keywordIds, keywordNames),
            ],
        ],
      );
      _fillTemplateSheet(
        categoriesSheet,
        [
          for (final category in categories)
            [
              category.name,
              _colorToHex(category.color),
              '',
            ],
        ],
      );
      _fillTemplateSheet(
        establishmentsSheet,
        [
          for (final establishment in establishments)
            [
              establishment.name,
              categoryNames[establishment.categoryId] ?? '',
              _keywordsLabel(establishment.keywordIds, keywordNames),
            ],
        ],
      );
      _fillTemplateSheet(
        keywordsSheet,
        [
          for (final keyword in keywords) [keyword.name],
        ],
      );
      _fillTemplateSheet(
        limitsSheet,
        [
          for (final limit in limits)
            [
              _formatCurrency(limit.amount),
              incomeNames[limit.incomeId] ?? '',
              _exportLimitPeriod(limit.period),
              _normalizeRuleLabel(_exportLimitPeriod(limit.period)) == 'semanal'
                  ? '${limit.resetWeekday ?? ''}'
                  : '',
              _normalizeRuleLabel(_exportLimitPeriod(limit.period)) ==
                      'personalizado'
                  ? '${limit.intervalDays ?? ''}'
                  : '',
              formatter.format(limit.startAt),
              limit.isRecurring ? 'sim' : 'nao',
              limit.categoryId != null
                  ? (categoryNames[limit.categoryId!] ?? '')
                  : '',
              limit.resetOnIncomeDate ? 'sim' : 'nao',
            ],
        ],
      );
      _fillTemplateSheet(
        settingsSheet,
        [
          [settings.currencySymbol],
        ],
      );

      final bytes = workbook.encode();
      if (bytes == null) {
        throw const FormatException('Falha ao gerar a planilha.');
      }
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/finas_export_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      );
      await file.writeAsBytes(bytes, flush: true);
      if (!context.mounted) return;
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Exportação completa (XLSX)',
      );
    } catch (error) {
      _showUserError(context, _friendlyExportError(error));
    }
  }

  Future<void> _downloadTemplate(BuildContext context) async {
    try {
      final data = await rootBundle.load(
        'assets/templates/modelo_finas.xlsx',
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/modelo_finas.xlsx');
      await file.writeAsBytes(
        data.buffer.asUint8List(),
        flush: true,
      );
      if (!context.mounted) return;
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Planilha modelo do Finas App',
      );
    } catch (error) {
      _showUserError(context, _friendlyExportError(error));
    }
  }

  void _fillTemplateSheet(
    excel.Sheet sheet,
    List<List<String>> rows,
  ) {
    for (var rowIndex = sheet.maxRows - 1; rowIndex >= 1; rowIndex--) {
      sheet.removeRow(rowIndex);
    }
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      for (var columnIndex = 0; columnIndex < row.length; columnIndex++) {
        sheet
            .cell(
              excel.CellIndex.indexByColumnRow(
                columnIndex: columnIndex,
                rowIndex: i + 1,
              ),
            )
            .value = excel.TextCellValue(row[columnIndex]);
      }
    }
  }

  String _keywordsLabel(List<String> ids, Map<String, String> keywordNames) {
    if (ids.isEmpty) return '';
    final labels = [
      for (final id in ids)
        if (keywordNames[id] != null) keywordNames[id]!,
    ];
    return labels.join(';');
  }

  List<String> _splitKeywords(String raw) {
    if (raw.trim().isEmpty) return const [];
    return raw
        .split(RegExp('[,;]'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }

  List<String> _keywordIdsFromCell(
    WidgetRef ref,
    Map<String, String> keywordByName,
    String raw,
  ) {
    final names = _splitKeywords(raw);
    if (names.isEmpty) return const [];
    final ids = <String>{};
    for (final name in names) {
      final key = _normalize(name);
      if (key.isEmpty) continue;
      var id = keywordByName[key];
      if (id == null) {
        final created = ref.read(keywordsProvider.notifier).add(name);
        id = created.id;
        keywordByName[key] = id;
      }
      ids.add(id);
    }
    return ids.toList(growable: false);
  }

  String _colorToHex(int value) {
    return '#${value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  void _showUserError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _friendlyImportError(Object error) {
    final raw = error.toString().toLowerCase();
    if (raw.contains('format') || raw.contains('xlsx')) {
      return 'Não consegui ler a planilha. Verifique o formato e tente novamente.';
    }
    if (raw.contains('permiss') || raw.contains('access')) {
      return 'Sem permissão para acessar o arquivo.';
    }
    if (raw.contains('path') || raw.contains('arquivo inválido')) {
      return 'Não foi possível acessar o arquivo selecionado.';
    }
    return 'Falha na importação. Tente novamente.';
  }

  String _friendlyExportError(Object error) {
    final raw = error.toString().toLowerCase();
    if (raw.contains('permiss') || raw.contains('access')) {
      return 'Sem permissão para salvar ou compartilhar o arquivo.';
    }
    if (raw.contains('share')) {
      return 'Não foi possível abrir o compartilhamento.';
    }
    return 'Falha na exportação. Tente novamente.';
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({
    required this.selectedId,
    required this.onChanged,
  });

  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final themes = homeThemes(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final theme in themes)
          _ThemeCard(
            theme: theme,
            selected: theme.id == selectedId,
            onTap: () => onChanged(theme.id),
          ),
      ],
    );
  }
}

class _ThemePreviewSkeleton extends StatelessWidget {
  const _ThemePreviewSkeleton({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 140,
              height: 64,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 8,
                      width: 56,
                      decoration: BoxDecoration(
                        color: scheme.primary.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: scheme.secondary.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: scheme.tertiary.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color:
                                  scheme.primaryContainer.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color:
                                  scheme.surfaceContainerLow.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(6),
                            ),
            ),
          ),
        ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final HomeTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: 160,
          height: 108,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  selected ? theme.scheme.primary : theme.scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _ThemePreviewSkeleton(scheme: theme.scheme),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  theme.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: theme.scheme.onSurface,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
