import '../entities/guardian_home_summary.dart';
import '../entities/home_summary.dart';

/// Temporary source of calm, non-clinical examples for the guardian home.
///
/// It keeps no data and will be replaced by real routine, activity and history
/// repositories when those flows are implemented.
abstract interface class GuardianHomeRepository {
  Future<GuardianHomeSummary> getSummary();
}

const GuardianHomeSummary demoGuardianHomeSummary = GuardianHomeSummary(
  guardianName: 'Ana',
  childName: 'Lucas',
  childAgeLabel: '(7 anos)',
  intro: 'Veja como foi o dia do Lucas hoje com carinho e tranquilidade.',
  daySummary: GuardianDaySummary(
    weekdayLabel: 'Segunda-feira',
    activityCount: 4,
    minutesLabel: '32 m',
    routine: HomeRoutineProgress(completed: 4, total: 5),
    routineLabel: 'Rotina matinal e tarde',
  ),
  notes:
      'Lucas explorou jogos de memória e completou as etapas da manhã sem '
      'pressa. Um dia sereno.',
  recentActivities: <GuardianRecentActivity>[
    GuardianRecentActivity(
      kind: GuardianActivityKind.memory,
      categoryLabel: 'Memória e Atenção',
      statusLabel: 'Concluída (8 min)',
      title: 'Jogo da Memória: Bichinhos',
      description: 'Completou os 6 pares e comemorou com palminhas.',
    ),
    GuardianRecentActivity(
      kind: GuardianActivityKind.emotions,
      categoryLabel: 'Expressão Emocional',
      statusLabel: 'Concluída (5 min)',
      title: 'Como Estou Me Sentindo?',
      description: 'Identificou a emoção "Alegre e Tranquilo".',
    ),
    GuardianRecentActivity(
      kind: GuardianActivityKind.focus,
      categoryLabel: 'Foco e Respiração',
      statusLabel: 'Pausado com calma',
      title: 'Labirinto da Calma',
      description:
          'Pausou na etapa 2 para respirar. Tudo bem continuar quando quiser.',
    ),
  ],
  suggestion: GuardianSuggestion(
    title: 'Sugestão carinhosa para hoje',
    description:
        'Que tal experimentar a "Hora do Lanche" juntos? Uma atividade prática '
        'de autonomia visual para preparar uma fruta ou lanchinho em pequenas '
        'etapas previsíveis e prazerosas.',
    actionLabel: 'Ver atividade',
  ),
  quickAccess: <GuardianQuickAccess>[
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.history,
      label: 'Histórico',
    ),
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.routine,
      label: 'Rotina',
    ),
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.activities,
      label: 'Atividades',
    ),
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.preferences,
      label: 'Preferências',
    ),
  ],
);

class InMemoryGuardianHomeRepository implements GuardianHomeRepository {
  const InMemoryGuardianHomeRepository([
    this.summary = demoGuardianHomeSummary,
  ]);

  final GuardianHomeSummary summary;

  @override
  Future<GuardianHomeSummary> getSummary() async => summary;
}
