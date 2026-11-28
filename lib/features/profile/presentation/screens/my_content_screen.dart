import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../petitions/data/repositories/petitions_repository_impl.dart';
import '../../../petitions/domain/entities/petition_entity.dart';
import '../../../petitions/presentation/widgets/petition_card.dart';
import '../../../polls/data/repositories/polls_repository_impl.dart';
import '../../../polls/domain/entities/poll_entity.dart';
import '../../../polls/presentation/widgets/poll_card.dart';

class MyContentScreen extends ConsumerStatefulWidget {
  const MyContentScreen({super.key});

  @override
  ConsumerState<MyContentScreen> createState() => _MyContentScreenState();
}

class _MyContentScreenState extends ConsumerState<MyContentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<PollEntity> _myPolls = [];
  List<PetitionEntity> _myPetitions = [];
  bool _loadingPolls = true;
  bool _loadingPetitions = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _loadingPolls = true;
      _loadingPetitions = true;
    });

    try {
      final pollsDto = await ref.read(pollsRepositoryProvider).getMyPolls();
      if (mounted) {
        setState(() {
          _myPolls = pollsDto.polls;
          _loadingPolls = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingPolls = false);
    }

    try {
      final petitionsDto = await ref.read(petitionsRepositoryProvider).getMyPetitions();
      if (mounted) {
        setState(() {
          _myPetitions = petitionsDto.petitions;
          _loadingPetitions = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingPetitions = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mon contenu citoyen', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.profile_myPolls),
            Tab(text: l10n.profile_myPetitions),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Polls tab
          RefreshIndicator(
            onRefresh: _loadData,
            child: _loadingPolls
                ? const Center(child: CircularProgressIndicator())
                : _myPolls.isEmpty
                    ? Center(
                        child: Text(
                          l10n.poll_empty,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _myPolls.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final poll = _myPolls[index];
                          return PollCard(
                            poll: poll,
                            onTap: () async {
                              await context.push(AppRoutes.pollDetail(poll.id));
                              if (mounted) _loadData();
                            },
                          );
                        },
                      ),
          ),

          // Petitions tab
          RefreshIndicator(
            onRefresh: _loadData,
            child: _loadingPetitions
                ? const Center(child: CircularProgressIndicator())
                : _myPetitions.isEmpty
                    ? Center(
                        child: Text(
                          l10n.petition_empty,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _myPetitions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final petition = _myPetitions[index];
                          return PetitionCard(
                            petition: petition,
                            onTap: () async {
                              await context.push(AppRoutes.petitionDetail(petition.id));
                              if (mounted) _loadData();
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
