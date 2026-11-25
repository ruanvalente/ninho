import '../entities/home_summary.dart';

/// Read model for the child home. The View never sees this contract.
abstract class HomeRepository {
  Future<HomeSummary> getSummary();
}

/// Calm sample content used until the real flows exist.
const HomeSummary demoHomeSummary = HomeSummary(
  routine: HomeRoutineProgress(
    completed: 3,
    total: 5,
    nextStep: 'Preparar mochila',
  ),
  continueActivity: HomeContinueActivity(
    title: 'Jogo da Memória',
    subtitle: 'Memória · Nível suave',
    progressLabel: '6 de 10 pares encontrados',
  ),
  suggestions: <HomeSuggestion>[
    HomeSuggestion(
      category: HomeCategory.attention,
      title: 'Foco e detalhes',
      subtitle: 'Notar pequenos detalhes.',
    ),
    HomeSuggestion(
      category: HomeCategory.memory,
      title: 'Lembrar sequências',
      subtitle: 'Observar o que vem depois.',
    ),
    HomeSuggestion(
      category: HomeCategory.emotions,
      title: 'Reconhecer expressões',
      subtitle: 'Olhar para sentimentos simples.',
    ),
    HomeSuggestion(
      category: HomeCategory.communication,
      title: 'Palavras e figuras',
      subtitle: 'Unir imagem e palavra.',
    ),
  ],
  achievement: HomeAchievement(
    title: 'Você completou 3 atividades hoje!',
    message:
        'Parabéns pelo seu tempo e dedicação{name}! Cada passo conta muito no seu próprio ritmo.',
  ),
);

/// Temporary in-memory source for the MVP home (issues #10-#12).
///
/// It holds no child data, no clinical information and no persistence. Real
/// activity, routine and achievement repositories will replace it later.
class InMemoryHomeRepository implements HomeRepository {
  const InMemoryHomeRepository({this.summary = demoHomeSummary});

  final HomeSummary summary;

  @override
  Future<HomeSummary> getSummary() async => summary;
}
