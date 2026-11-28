import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../ai/presentation/widgets/ai_assistant_sheets.dart';
import '../../../groups/presentation/widgets/target_groups_selector.dart';
import '../../data/repositories/polls_repository_impl.dart';
import '../providers/polls_notifier.dart';

class CreatePollScreen extends ConsumerStatefulWidget {
  const CreatePollScreen({super.key});

  @override
  ConsumerState<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends ConsumerState<CreatePollScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  DateTime _endAt = DateTime.now().add(const Duration(days: 7));
  String _visibility = 'public';
  String _resultVisibility = 'immediate';
  String _voterVisibility = 'hidden';
  Set<String> _selectedGroupIds = {};
  bool _includeSubgroups = false;
  bool _aiGenerated = false;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _openAiSuggestion() async {
    final suggestion = await showAiPollSuggestionSheet(context, ref);
    if (suggestion == null || !mounted) return;

    setState(() {
      _titleController.text = suggestion.title;
      _descController.text = suggestion.description;
      for (final controller in _optionControllers) {
        controller.dispose();
      }
      _optionControllers.clear();
      for (final opt in suggestion.options.take(10)) {
        _optionControllers.add(TextEditingController(text: opt));
      }
      while (_optionControllers.length < 2) {
        _optionControllers.add(TextEditingController());
      }
      _aiGenerated = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.success,
        content: Text('Suggestion IA appliquée ! Vérifiez et ajustez avant publication.'),
      ),
    );
  }

  Future<void> _improveDescriptionWithAi() async {
    final improved = await showAiImproveTextSheet(
      context,
      ref,
      originalText: _descController.text,
    );
    if (improved != null && mounted) {
      setState(() {
        _descController.text = improved;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_optionControllers.length < 10) {
      setState(() {
        _optionControllers.add(TextEditingController());
      });
    }
  }

  void _removeOption(int index) {
    if (_optionControllers.length > 2) {
      setState(() {
        _optionControllers[index].dispose();
        _optionControllers.removeAt(index);
      });
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final initialDate = _endAt.isBefore(todayStart) ? todayStart : _endAt;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: todayStart,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (pickedDate == null || !mounted) return;

    final isToday = pickedDate.year == now.year &&
        pickedDate.month == now.month &&
        pickedDate.day == now.day;

    // Default to a safe future time when picking today
    DateTime suggestedTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      _endAt.hour,
      _endAt.minute,
    );
    if (isToday && !suggestedTime.isAfter(now.add(const Duration(minutes: 5)))) {
      final plusTwoHours = now.add(const Duration(hours: 2));
      suggestedTime = plusTwoHours.day == now.day
          ? plusTwoHours
          : DateTime(now.year, now.month, now.day, 23, 59);
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(suggestedTime),
    );

    if (pickedTime != null && mounted) {
      final candidate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      if (!candidate.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.error,
            content: Text('L\'heure de fin doit être postérieure à l\'heure actuelle.'),
          ),
        );
        return;
      }

      setState(() {
        _endAt = candidate;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_endAt.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      setState(() {
        _errorMessage = 'La date et l\'heure de fin doivent être dans le futur.';
      });
      return;
    }

    if (_visibility != 'public' && _selectedGroupIds.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez sélectionner au moins un groupe cible.';
      });
      return;
    }

    final options = _optionControllers
        .map((c) => {'text': c.text.trim()})
        .where((opt) => opt['text']!.isNotEmpty)
        .toList();

    if (options.length < 2) {
      setState(() {
        _errorMessage = 'Au moins 2 options sont requises.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(pollsRepositoryProvider);
      final payload = {
        'title': _titleController.text.trim(),
        if (_descController.text.trim().isNotEmpty)
          'description': _descController.text.trim(),
        'options': options,
        'visibility': _visibility,
        if (_visibility != 'public') ...{
          'targetGroups': _selectedGroupIds.toList(),
          'includeSubgroups': _includeSubgroups,
        },
        'resultVisibility': _resultVisibility,
        'voterVisibility': _voterVisibility,
        'endAt': _endAt.toUtc().toIso8601String(),
        'aiGenerated': _aiGenerated,
      };

      final poll = await repo.createPoll(payload);

      // Refresh list
      ref.read(pollsListNotifierProvider.notifier).fetchPolls(refresh: true, force: true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sondage créé avec succès !'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pushReplacement(AppRoutes.pollDetail(poll.id));
      }
    } on AppException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Impossible de créer le sondage. Vérifiez vos données.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.poll_createTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.error, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // AI Suggestion Banner
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assistant IA SAWTY',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          Text(
                            'Générer titre, description et options neutres',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _openAiSuggestion,
                      child: const Text('Suggérer'),
                    ),
                  ],
                ),
              ),

              // Title
              Text(
                l10n.poll_question,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Aménagement du parc municipal',
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 5) {
                    return 'Le titre doit contenir au moins 5 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.poll_description,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  TextButton.icon(
                    onPressed: _improveDescriptionWithAi,
                    icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                    label: const Text('Améliorer IA'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Précisez le contexte du sondage...',
                ),
              ),
              const SizedBox(height: 20),

              // Options
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.poll_options,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  TextButton.icon(
                    onPressed: _optionControllers.length < 10 ? _addOption : null,
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: Text(l10n.poll_addOption),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _optionControllers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _optionControllers[index],
                          decoration: InputDecoration(
                            hintText: 'Option ${index + 1}',
                            prefixIcon: Container(
                              margin: const EdgeInsets.all(12),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withValues(alpha: 0.1),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Option requise';
                            }
                            return null;
                          },
                        ),
                      ),
                      if (_optionControllers.length > 2)
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                          onPressed: () => _removeOption(index),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // End Date
              Text(
                l10n.poll_endDate,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickEndDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        '${_endAt.day}/${_endAt.month}/${_endAt.year} à ${_endAt.hour.toString().padLeft(2, '0')}:${_endAt.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Visibility & Settings Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Visibilité & Résultats',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _visibility,
                      decoration: const InputDecoration(labelText: 'Visibilité'),
                      items: const [
                        DropdownMenuItem(value: 'public', child: Text('Public (Tous les citoyens)')),
                        DropdownMenuItem(value: 'groups', child: Text('Groupes ciblés')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _visibility = val);
                      },
                    ),
                    if (_visibility != 'public') ...[
                      const SizedBox(height: 12),
                      TargetGroupsSelector(
                        selectedGroupIds: _selectedGroupIds,
                        includeSubgroups: _includeSubgroups,
                        onSelectionChanged: (ids) => setState(() => _selectedGroupIds = ids),
                        onIncludeSubgroupsChanged: (val) => setState(() => _includeSubgroups = val),
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _resultVisibility,
                      decoration: const InputDecoration(labelText: 'Affichage des résultats'),
                      items: const [
                        DropdownMenuItem(value: 'immediate', child: Text('Immédiat après le vote')),
                        DropdownMenuItem(value: 'after_closure', child: Text('À la clôture du vote')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _resultVisibility = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _voterVisibility,
                      decoration: const InputDecoration(labelText: 'Identité des votants'),
                      items: const [
                        DropdownMenuItem(value: 'hidden', child: Text('Anonyme / Masqué')),
                        DropdownMenuItem(value: 'public', child: Text('Visible par tous')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _voterVisibility = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          l10n.poll_createTitle,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
