import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cooking_step.dart';
import '../../domain/repositories/meal_repository.dart';
import '../../domain/services/instruction_parser.dart';
import '../cubits/cooking_timer_cubit.dart';
import '../cubits/meal_detail_cubit.dart';
import '../utils/french_labels.dart';
import '../widgets/circular_timer_widget.dart';
import '../widgets/state_views.dart';

/// Mode cuisine : une étape par page ([PageView]), avec un minuteur circulaire
/// partagé au-dessus du [PageView] pour continuer de tourner en changeant d'étape.
class CookModeScreen extends StatelessWidget {
  const CookModeScreen({
    super.key,
    required this.mealId,
  });

  final String mealId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              MealDetailCubit(context.read<MealRepository>())..loadMeal(mealId),
        ),
        BlocProvider(
          create: (_) => CookingTimerCubit(initialSeconds: 300),
        ),
      ],
      child: _CookModeView(mealId: mealId),
    );
  }
}

class _CookModeView extends StatefulWidget {
  const _CookModeView({required this.mealId});

  final String mealId;

  @override
  State<_CookModeView> createState() => _CookModeViewState();
}

class _CookModeViewState extends State<_CookModeView> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _showDurationPicker(BuildContext context) async {
    const presets = [
      (label: '1 min', duration: Duration(minutes: 1)),
      (label: '3 min', duration: Duration(minutes: 3)),
      (label: '5 min', duration: Duration(minutes: 5)),
      (label: '10 min', duration: Duration(minutes: 10)),
      (label: '15 min', duration: Duration(minutes: 15)),
      (label: '20 min', duration: Duration(minutes: 20)),
      (label: '30 min', duration: Duration(minutes: 30)),
    ];

    final selected = await showDialog<Duration>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Durée du minuteur'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in presets)
              ActionChip(
                label: Text(preset.label),
                onPressed: () => Navigator.of(dialogContext).pop(preset.duration),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );

    if (selected != null && context.mounted) {
      context.read<CookingTimerCubit>().setDuration(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealDetailCubit, MealDetailState>(
      builder: (context, state) {
        return switch (state) {
          MealDetailInitial() || MealDetailLoading() => Scaffold(
              appBar: AppBar(title: const Text('Mode cuisine')),
              body: const LoadingView(label: 'Préparation des étapes…'),
            ),
          MealDetailError(:final message) => Scaffold(
              appBar: AppBar(title: const Text('Mode cuisine')),
              body: ErrorView(
                message: message,
                onRetry: () =>
                    context.read<MealDetailCubit>().loadMeal(widget.mealId),
              ),
            ),
          MealDetailLoaded(:final meal) => _buildCookBody(
              context,
              mealName: meal.name,
              steps: InstructionParser.parse(meal.instructions),
            ),
        };
      },
    );
  }

  Widget _buildCookBody(
    BuildContext context, {
    required String mealName,
    required List<CookingStep> steps,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(mealName)),
        body: const EmptyView(
          icon: Icons.menu_book_outlined,
          title: 'Aucune étape disponible',
          message: 'Cette recette ne contient pas d’instructions détaillées.',
        ),
      );
    }

    final safeIndex = _currentIndex.clamp(0, steps.length - 1);
    final progress = (safeIndex + 1) / steps.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          mealName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: progress),
        ),
      ),
      body: Column(
        children: [
          // Le minuteur est placé au-dessus du PageView afin de rester actif
          // et intact lorsque l'utilisateur change d'étape.
          BlocBuilder<CookingTimerCubit, CookingTimerState>(
            builder: (context, timerState) {
              return CircularTimerWidget(
                timerState: timerState,
                onToggle: () => context.read<CookingTimerCubit>().toggle(),
                onReset: () => context.read<CookingTimerCubit>().reset(),
                onAddThirtySeconds: () =>
                    context.read<CookingTimerCubit>().addSeconds(30),
                onPickDuration: () => _showDurationPicker(context),
              );
            },
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: steps.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final step = steps[index];
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Card(
                        elevation: 0,
                        color: colorScheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: BorderSide(color: colorScheme.outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Étape ${step.index} / ${steps.length}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                step.text,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (step.suggestedDuration
                                  case final Duration suggested) ...[
                                const SizedBox(height: 24),
                                FilledButton.tonalIcon(
                                  onPressed: () {
                                    context
                                        .read<CookingTimerCubit>()
                                        .setDuration(suggested);
                                    context.read<CookingTimerCubit>().start();
                                  },
                                  icon: const Icon(Icons.timer_rounded),
                                  label: Text(
                                    'Lancer le minuteur (${FrenchLabels.formatDuration(suggested)})',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: safeIndex > 0
                          ? () => _pageController.previousPage(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutCubic,
                              )
                          : null,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Précédent'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: safeIndex < steps.length - 1
                        ? FilledButton.icon(
                            onPressed: () => _pageController.nextPage(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                            ),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Suivant'),
                          )
                        : FilledButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Terminer'),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
