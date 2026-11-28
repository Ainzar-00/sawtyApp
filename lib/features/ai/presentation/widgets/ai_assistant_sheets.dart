import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/entities/ai_suggestions.dart';

String _mapAiError(AppException e) {
  switch (e.code) {
    case 'AI_NOT_CONFIGURED':
      return 'Le service IA n\'est pas encore configuré sur le serveur (clé OpenRouter manquante).';
    case 'AI_QUOTA_EXCEEDED':
    case 'AI_PROVIDER_QUOTA':
      return 'Quota journalier de suggestions IA atteint. Réessayez plus tard.';
    case 'AI_TIMEOUT':
      return 'La génération IA a pris trop de temps. Veuillez réessayer.';
    default:
      return e.message;
  }
}

Future<AiPollSuggestion?> showAiPollSuggestionSheet(
  BuildContext context,
  WidgetRef ref,
) {
  final defaultLang = ref.read(localeProvider).languageCode;
  return showModalBottomSheet<AiPollSuggestion>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AiPollSheet(initialLanguage: defaultLang),
  );
}

Future<AiPetitionSuggestion?> showAiPetitionSuggestionSheet(
  BuildContext context,
  WidgetRef ref,
) {
  final defaultLang = ref.read(localeProvider).languageCode;
  return showModalBottomSheet<AiPetitionSuggestion>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AiPetitionSheet(initialLanguage: defaultLang),
  );
}

Future<String?> showAiImproveTextSheet(
  BuildContext context,
  WidgetRef ref, {
  required String originalText,
}) {
  final defaultLang = ref.read(localeProvider).languageCode;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AiImproveTextSheet(
      originalText: originalText,
      initialLanguage: defaultLang,
    ),
  );
}

class _AiPollSheet extends ConsumerStatefulWidget {
  final String initialLanguage;

  const _AiPollSheet({required this.initialLanguage});

  @override
  ConsumerState<_AiPollSheet> createState() => _AiPollSheetState();
}

class _AiPollSheetState extends ConsumerState<_AiPollSheet> {
  final _topicController = TextEditingController();
  final _contextController = TextEditingController();
  final _audienceController = TextEditingController();
  late String _language;
  int _optionCount = 4;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _language = ['fr', 'ar', 'en'].contains(widget.initialLanguage)
        ? widget.initialLanguage
        : 'fr';
  }

  @override
  void dispose() {
    _topicController.dispose();
    _contextController.dispose();
    _audienceController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_topicController.text.trim().length < 3) {
      setState(() => _error = 'Saisissez un sujet (minimum 3 caractères).');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final suggestion = await ref.read(aiRepositoryProvider).generatePoll(
            topic: _topicController.text.trim(),
            description: _contextController.text.trim(),
            audience: _audienceController.text.trim(),
            optionCount: _optionCount,
            language: _language,
          );
      if (mounted) {
        Navigator.pop(context, suggestion);
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = _mapAiError(e);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Impossible de générer la suggestion pour le moment.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Assistant IA • Suggérer un sondage',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(
                labelText: 'Sujet ou idée principale *',
                hintText: 'Ex: Améliorer les espaces verts du campus',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contextController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Contexte (facultatif)',
                hintText: 'Budget participatif, priorités étudiantes...',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _audienceController,
                    decoration: const InputDecoration(
                      labelText: 'Public cible',
                      hintText: 'Étudiants, habitants...',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _language,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Langue'),
                    items: const [
                      DropdownMenuItem(value: 'fr', child: Text('Français', overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'ar', child: Text('العربية', overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'en', child: Text('English', overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _language = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Nombre d\'options : $_optionCount',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Expanded(
                  child: Slider(
                    value: _optionCount.toDouble(),
                    min: 2,
                    max: 8,
                    divisions: 6,
                    label: '$_optionCount',
                    onChanged: (v) => setState(() => _optionCount = v.round()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _generate,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(_isLoading ? 'Génération en cours...' : 'Générer la suggestion'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiPetitionSheet extends ConsumerStatefulWidget {
  final String initialLanguage;

  const _AiPetitionSheet({required this.initialLanguage});

  @override
  ConsumerState<_AiPetitionSheet> createState() => _AiPetitionSheetState();
}

class _AiPetitionSheetState extends ConsumerState<_AiPetitionSheet> {
  final _topicController = TextEditingController();
  final _problemController = TextEditingController();
  final _outcomeController = TextEditingController();
  final _recipientController = TextEditingController();
  late String _language;
  String _tone = 'neutral';
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _language = ['fr', 'ar', 'en'].contains(widget.initialLanguage)
        ? widget.initialLanguage
        : 'fr';
  }

  @override
  void dispose() {
    _topicController.dispose();
    _problemController.dispose();
    _outcomeController.dispose();
    _recipientController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_topicController.text.trim().length < 3) {
      setState(() => _error = 'Saisissez un sujet (minimum 3 caractères).');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final suggestion = await ref.read(aiRepositoryProvider).generatePetition(
            topic: _topicController.text.trim(),
            problem: _problemController.text.trim(),
            desiredOutcome: _outcomeController.text.trim(),
            recipient: _recipientController.text.trim(),
            tone: _tone,
            language: _language,
          );
      if (mounted) {
        Navigator.pop(context, suggestion);
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = _mapAiError(e);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Impossible de générer la pétition pour le moment.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: AppColors.secondary),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Assistant IA • Rédiger une pétition',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(
                labelText: 'Objet de la pétition *',
                hintText: 'Ex: Éclairage sécurisé près du campus',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _problemController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Problème constaté (facultatif)',
                hintText: 'Zones sombres le soir...',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _outcomeController,
              decoration: const InputDecoration(
                labelText: 'Solution souhaitée (facultatif)',
                hintText: 'Installation de lampadaires LED',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _recipientController,
              decoration: const InputDecoration(
                labelText: 'Destinataire (facultatif)',
                hintText: 'Commune / Direction',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _tone,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Ton'),
                    items: const [
                      DropdownMenuItem(value: 'neutral', child: Text('Neutre', overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'formal', child: Text('Formel', overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'firm', child: Text('Ferme', overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _tone = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _language,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Langue'),
                    items: const [
                      DropdownMenuItem(value: 'fr', child: Text('Français', overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'ar', child: Text('العربية', overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'en', child: Text('English', overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _language = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _generate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
              ),
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(_isLoading ? 'Rédaction en cours...' : 'Générer la pétition'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiImproveTextSheet extends ConsumerStatefulWidget {
  final String originalText;
  final String initialLanguage;

  const _AiImproveTextSheet({
    required this.originalText,
    required this.initialLanguage,
  });

  @override
  ConsumerState<_AiImproveTextSheet> createState() => _AiImproveTextSheetState();
}

class _AiImproveTextSheetState extends ConsumerState<_AiImproveTextSheet> {
  String _action = 'clarity';
  late String _language;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _language = ['fr', 'ar', 'en'].contains(widget.initialLanguage)
        ? widget.initialLanguage
        : 'fr';
  }

  Future<void> _improve() async {
    if (widget.originalText.trim().length < 20) {
      setState(() => _error = 'Saisissez au moins 20 caractères pour améliorer le texte.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await ref.read(aiRepositoryProvider).improveText(
            text: widget.originalText.trim(),
            action: _action,
            language: _language,
          );
      if (mounted) {
        Navigator.pop(context, result.text);
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = _mapAiError(e);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Impossible d\'améliorer ce texte pour le moment.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Améliorer le texte avec l\'IA',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.errorBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<String>(
            initialValue: _action,
            decoration: const InputDecoration(labelText: 'Objectif d\'amélioration'),
            items: const [
              DropdownMenuItem(value: 'clarity', child: Text('Plus clair et lisible')),
              DropdownMenuItem(value: 'grammar', child: Text('Corriger l\'orthographe / grammaire')),
              DropdownMenuItem(value: 'concise', child: Text('Plus concis')),
              DropdownMenuItem(value: 'neutral', child: Text('Ton neutre et objectif')),
              DropdownMenuItem(value: 'structure', child: Text('Mieux structuré')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _action = v);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _language,
            decoration: const InputDecoration(labelText: 'Langue'),
            items: const [
              DropdownMenuItem(value: 'fr', child: Text('Français')),
              DropdownMenuItem(value: 'ar', child: Text('العربية')),
              DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _language = v);
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _improve,
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.auto_fix_high_rounded),
            label: Text(_isLoading ? 'Amélioration...' : 'Appliquer l\'amélioration IA'),
          ),
        ],
      ),
    );
  }
}
