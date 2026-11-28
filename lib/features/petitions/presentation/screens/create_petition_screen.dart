import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../ai/presentation/widgets/ai_assistant_sheets.dart';
import '../../../groups/presentation/widgets/target_groups_selector.dart';
import '../../data/repositories/petitions_repository_impl.dart';
import '../providers/petitions_notifier.dart';

class CreatePetitionScreen extends ConsumerStatefulWidget {
  const CreatePetitionScreen({super.key});

  @override
  ConsumerState<CreatePetitionScreen> createState() => _CreatePetitionScreenState();
}

class _CreatePetitionScreenState extends ConsumerState<CreatePetitionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _targetController = TextEditingController();

  DateTime? _endAt;
  String _visibility = 'public';
  Set<String> _selectedGroupIds = {};
  bool _includeSubgroups = false;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _openAiSuggestion() async {
    final suggestion = await showAiPetitionSuggestionSheet(context, ref);
    if (suggestion == null || !mounted) return;

    setState(() {
      _titleController.text = suggestion.title;
      _descController.text = suggestion.description;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.success,
        content: Text('Suggestion IA appliquée ! Vérifiez le texte avant de publier.'),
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
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final initialDate = (_endAt != null && !_endAt!.isBefore(todayStart))
        ? _endAt!
        : todayStart;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: todayStart,
      lastDate: now.add(const Duration(days: 730)),
    );

    if (pickedDate == null || !mounted) return;

    final defaultTime = _endAt != null
        ? TimeOfDay.fromDateTime(_endAt!)
        : const TimeOfDay(hour: 23, minute: 59);

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: defaultTime,
    );

    final hour = pickedTime?.hour ?? 23;
    final minute = pickedTime?.minute ?? 59;
    final candidate = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      hour,
      minute,
      59,
    );

    if (!candidate.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.error,
            content: Text('La date et l\'heure limites doivent être dans le futur.'),
          ),
        );
      }
      return;
    }

    if (mounted) {
      setState(() {
        _endAt = candidate;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_endAt != null && !_endAt!.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      setState(() {
        _errorMessage = 'La date limite doit être dans le futur.';
      });
      return;
    }

    if (_visibility != 'public' && _selectedGroupIds.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez sélectionner au moins un groupe cible.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(petitionsRepositoryProvider);
      final targetSignatures = int.tryParse(_targetController.text.trim());

      final payload = <String, dynamic>{
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'visibility': _visibility,
        if (_visibility != 'public') ...{
          'targetGroups': _selectedGroupIds.toList(),
          'includeSubgroups': _includeSubgroups,
        },
        if (_endAt != null) 'endAt': _endAt!.toUtc().toIso8601String(),
        if (targetSignatures != null && targetSignatures > 0)
          'targetSignatures': targetSignatures,
      };

      final petition = await repo.createPetition(payload);

      // Refresh petition list
      ref.read(petitionsListNotifierProvider.notifier).fetchPetitions(refresh: true, force: true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pétition créée avec succès !'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pushReplacement(AppRoutes.petitionDetail(petition.id));
      }
    } on AppException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Impossible de créer la pétition. Vérifiez vos données.';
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
          l10n.petition_createTitle,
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
                  color: AppColors.secondary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: AppColors.secondary),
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
                            'Rédiger une pétition structurée automatiquement',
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
                l10n.petition_title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Pour un éclairage public sécurisé dans notre quartier',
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
                    l10n.petition_description,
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
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Détaillez votre requête citoyenne (minimum 20 caractères)...',
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 20) {
                    return 'La description doit contenir au moins 20 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Target Signatures
              Text(
                l10n.petition_targetSignatures,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Ex: 500 (facultatif)',
                  prefixIcon: Icon(Icons.track_changes_rounded, color: AppColors.secondary),
                ),
              ),
              const SizedBox(height: 20),

              // End Date
              const Text(
                'Date limite (facultative)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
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
                      const Icon(Icons.event_rounded, color: AppColors.secondary, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        _endAt != null
                            ? '${_endAt!.day.toString().padLeft(2, '0')}/${_endAt!.month.toString().padLeft(2, '0')}/${_endAt!.year} à ${_endAt!.hour.toString().padLeft(2, '0')}:${_endAt!.minute.toString().padLeft(2, '0')}'
                            : 'Aucune date limite',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      if (_endAt != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() => _endAt = null),
                        )
                      else
                        const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Visibility
              DropdownButtonFormField<String>(
                initialValue: _visibility,
                decoration: const InputDecoration(labelText: 'Visibilité'),
                items: const [
                  DropdownMenuItem(value: 'public', child: Text('Public (Accessible à tous)')),
                  DropdownMenuItem(value: 'groups', child: Text('Groupes ciblés')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _visibility = val);
                },
              ),
              if (_visibility != 'public') ...[
                const SizedBox(height: 14),
                TargetGroupsSelector(
                  selectedGroupIds: _selectedGroupIds,
                  includeSubgroups: _includeSubgroups,
                  onSelectionChanged: (ids) => setState(() => _selectedGroupIds = ids),
                  onIncludeSubgroupsChanged: (val) => setState(() => _includeSubgroups = val),
                ),
              ],
              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          l10n.petition_createTitle,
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
