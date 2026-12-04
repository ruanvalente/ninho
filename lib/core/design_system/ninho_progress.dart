import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class NinhoProgress extends StatelessWidget {
  const NinhoProgress({
    super.key,
    required this.semanticLabel,
    this.value,
  }) : assert(value == null || (value >= 0 && value <= 1));

  final String semanticLabel;
  final double? value;

  @override
  Widget build(BuildContext context) {
    // A barreira semântica mantém a barra como um nó próprio: sem ela, o
    // Semantics do InkWell do NinhoCard absorve o rótulo e o valor da barra
    // junto com os textos do cartão, e o leitor de tela anuncia o resumo
    // duas vezes ("<resumo>\n<resumo>\n<NN%>").
    return Semantics(
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.progressHeight / 2),
        child: LinearProgressIndicator(
          value: value,
          minHeight: AppSizes.progressHeight,
          semanticsLabel: semanticLabel,
          semanticsValue: value == null
              ? null
              : '${(value! * 100).round()}%' ,
        ),
      ),
    );
  }
}
