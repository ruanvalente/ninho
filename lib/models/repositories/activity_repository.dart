import '../entities/activity.dart';

/// Source of the activity catalog. The View never sees this contract.
abstract class ActivityRepository {
  Future<List<Activity>> getActivities();

  /// Returns `null` when the catalog has no activity with [id].
  Future<Activity?> getActivityById(String id);
}

/// Calm sample catalog from `PRODUCT.md` §42 until activities are persisted.
///
/// It holds no child data, no clinical information and no persistence.
const List<Activity> demoActivities = <Activity>[
  Activity(
    id: 'pares',
    title: 'Encontre os Pares',
    description: 'Encontre as figuras iguais no seu ritmo, com calma e atenção.',
    category: ActivityCategory.memory,
    difficulty: ActivityDifficulty.easy,
    estimatedMinutes: 5,
    objective: 'Associação visual e memória.',
    instructions: <String>[
      'Observe as figuras com calma.',
      'Vire duas cartas e compare o que aparece.',
      'Encontre os pares no seu próprio ritmo.',
    ],
  ),
  Activity(
    id: 'objeto',
    title: 'Encontre o Objeto',
    description: 'Observe a cena e encontre o objeto pedido, sem pressa.',
    category: ActivityCategory.attention,
    difficulty: ActivityDifficulty.calm,
    estimatedMinutes: 6,
    objective: 'Identificação e atenção seletiva.',
    instructions: <String>[
      'Olhe a cena com atenção.',
      'Procure o objeto pedido.',
      'Aponte para o objeto quando o encontrar.',
    ],
  ),
  Activity(
    id: 'sentimentos',
    title: 'Como ele está se sentindo?',
    description: 'Descubra o nome dos sentimentos de hoje com acolhimento.',
    category: ActivityCategory.emotions,
    difficulty: ActivityDifficulty.comfortable,
    estimatedMinutes: 4,
    objective: 'Reconhecimento de emoções em situações simples.',
    instructions: <String>[
      'Observe o rosto da figura.',
      'Escolha o sentimento que combina com a cena.',
      'Conte o que você notou, se quiser.',
    ],
  ),
  Activity(
    id: 'sequencia',
    title: 'O que vem depois?',
    description: 'Observe o padrão e escolha a figura que vem depois.',
    category: ActivityCategory.attention,
    difficulty: ActivityDifficulty.practical,
    estimatedMinutes: 5,
    objective: 'Reconhecimento de padrões.',
    instructions: <String>[
      'Observe a sequência de figuras.',
      'Note o que se repete.',
      'Escolha a figura que completa o padrão.',
    ],
  ),
  Activity(
    id: 'rotina-manha',
    title: 'Minha rotina da manhã',
    description: 'Coloque as etapas da manhã na ordem que faz sentido para você.',
    category: ActivityCategory.autonomy,
    difficulty: ActivityDifficulty.practical,
    estimatedMinutes: 5,
    objective: 'Ordenação visual de atividades.',
    instructions: <String>[
      'Olhe as figuras das etapas da manhã.',
      'Coloque cada figura na ordem do seu dia.',
      'Confira a sequência que você montou.',
    ],
  ),
];

class InMemoryActivityRepository implements ActivityRepository {
  const InMemoryActivityRepository({this.activities = demoActivities});

  final List<Activity> activities;

  @override
  Future<List<Activity>> getActivities() async =>
      List<Activity>.unmodifiable(activities);

  @override
  Future<Activity?> getActivityById(String id) async {
    for (final activity in activities) {
      if (activity.id == id) return activity;
    }
    return null;
  }
}
