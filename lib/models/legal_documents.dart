import 'entities/legal_document.dart';

/// Minuta dos textos legais do Ninho, em pt-BR.
///
/// Estes textos são uma versão mínima publicada para que o responsável
/// possa ler os documentos antes de aceitar o cadastro. Eles ainda passam
/// por revisão de produto e jurídico e **não são a versão final** — o
/// aviso de minuta aparece no topo de cada documento dentro do app e a
/// revisão é acompanhada pela issue #50 (mesmo rito da issue #23 do
/// ver-o-preço).
///
/// Quando um texto for revisado, incremente [LegalDocument.version] e
/// atualize [LegalDocument.updatedAt]: o cadastro registra a versão aceita
/// junto com a data, então a mudança de versão distingue os aceites.
const String _draftNotice =
    'Minuta — este texto ainda passará por revisão de produto e jurídico '
    'e não é a versão final.';

// final, e não const: DateTime não possui construtor const.
final LegalDocument termsOfUse = LegalDocument(
  id: 'terms-of-use',
  title: 'Termos de uso',
  version: '1.0',
  updatedAt: DateTime.utc(2026, 12, 4),
  draftNotice: _draftNotice,
  sections: <LegalSection>[
    LegalSection(
      heading: '1. O que é o Ninho',
      body:
          'O Ninho é um aplicativo para apoiar a rotina visual de crianças e '
          'adolescentes, com atividades e uma rotina diária organizadas pelo '
          'responsável. O aplicativo não diagnostica, não classifica, não '
          'avalia clinicamente e não substitui o acompanhamento de '
          'profissionais de saúde ou educação.',
    ),
    LegalSection(
      heading: '2. Quem pode usar',
      body:
          'A conta é criada por um responsável maior de 18 anos, que gerencia '
          'os perfis das crianças e adolescentes sob seus cuidados. O '
          'responsável é quem decide quais atividades e rotinas são adequadas '
          'para cada criança.',
    ),
    LegalSection(
      heading: '3. Sua conta',
      body:
          'Para criar a conta, o responsável informa nome, e-mail e senha. '
          'Mantenha esses dados de acesso em sigilo e não compartilhe sua '
          'senha. Você é responsável pelas ações feitas com a sua conta.',
    ),
    LegalSection(
      heading: '4. Uso das atividades e da rotina',
      body:
          'As atividades e as etapas da rotina são sugestões de organização '
          'do dia a dia, não avaliações, prescrições ou promessas de '
          'resultado. O responsável acompanha o uso e decide o que faz '
          'sentido para a criança.',
    ),
    LegalSection(
      heading: '5. Seus dados',
      body:
          'Coletamos apenas os dados necessários para o funcionamento do '
          'aplicativo, conforme a Política de Privacidade. Os dados da '
          'criança ficam armazenados no aparelho e não são compartilhados '
          'com terceiros.',
    ),
    LegalSection(
      heading: '6. Exclusão de dados e da conta',
      body:
          'O responsável pode excluir os dados da criança e a sua conta a '
          'qualquer momento, em Perfil, na seção de privacidade. A exclusão '
          'remove os dados locais do aparelho e, no caso da conta, a conta de '
          'acesso. Depois de excluída, a conta não pode ser recuperada.',
    ),
    LegalSection(
      heading: '7. Disponibilidade e mudanças',
      body:
          'O aplicativo e estes termos podem mudar com o tempo. Quando houver '
          'mudança relevante, publicaremos uma nova versão com data de '
          'atualização e pediremos um novo aceite quando for necessário. O '
          'uso continuado após a mudança indica concordância com a nova '
          'versão.',
    ),
    LegalSection(
      heading: '8. Contato',
      body:
          'Dúvidas sobre estes termos podem ser enviadas pelos canais de '
          'suporte do Ninho. Os canais oficiais serão informados aqui após '
          'a revisão de produto e jurídico.',
    ),
  ],
);

final LegalDocument privacyPolicy = LegalDocument(
  id: 'privacy-policy',
  title: 'Política de privacidade',
  version: '1.0',
  updatedAt: DateTime.utc(2026, 12, 4),
  draftNotice: _draftNotice,
  sections: <LegalSection>[
    LegalSection(
      heading: '1. Quais dados coletamos',
      body:
          'Do responsável: nome e e-mail informados no cadastro. Da criança '
          'ou adolescente: nome ou apelido, faixa etária aproximada e '
          'atividades favoritas, informados na configuração do perfil. Não '
          'coletamos dados médicos nem data de nascimento exata.',
    ),
    LegalSection(
      heading: '2. Para que usamos os dados',
      body:
          'Usamos os dados apenas para criar e manter a conta, montar o '
          'perfil e a rotina da criança e apresentar as atividades e o '
          'progresso. Não usamos os dados para outra finalidade nem para '
          'inferir diagnósticos ou condições clínicas.',
    ),
    LegalSection(
      heading: '3. Consentimento do responsável',
      body:
          'O cadastro exige o aceite explícito destes termos e desta '
          'política pelo responsável. Registramos a versão aceita e a data '
          'do aceite junto à conta. O responsável pode revisar os documentos '
          'a qualquer momento em Perfil.',
    ),
    LegalSection(
      heading: '4. Onde os dados ficam',
      body:
          'Os dados da criança, da rotina e das preferências ficam '
          'armazenados no aparelho. A conta de acesso é mantida pelo '
          'Firebase Authentication. Enquanto não houver sincronização remota, '
          'nenhum dado da criança é enviado para servidores.',
    ),
    LegalSection(
      heading: '5. Compartilhamento com terceiros',
      body:
          'Não compartilhamos, vendemos ou cedemos dados pessoais a '
          'terceiros. Os dados só são usados dentro do aplicativo, para as '
          'finalidades descritas nesta política.',
    ),
    LegalSection(
      heading: '6. Seus direitos',
      body:
          'O responsável pode acessar, corrigir e excluir os dados da '
          'criança, e excluir a sua conta, em Perfil, na seção de '
          'privacidade. A exclusão dos dados da criança remove o perfil e a '
          'rotina do aparelho; a exclusão da conta remove também o registro '
          'de consentimento e a conta de acesso.',
    ),
    LegalSection(
      heading: '7. Segurança',
      body:
          'O acesso à conta é protegido por e-mail e senha. Mantenha sua '
          'senha em sigilo e use uma senha que só você conheça. Se suspeitar '
          'de acesso indevido, altere sua senha e fale com o suporte.',
    ),
    LegalSection(
      heading: '8. Crianças e adolescentes',
      body:
          'Os dados de crianças e adolescentes são tratados somente com o '
          'consentimento do responsável e com minimização: coletamos apenas '
          'o necessário para o funcionamento do aplicativo.',
    ),
    LegalSection(
      heading: '9. Mudanças nesta política',
      body:
          'Quando esta política mudar, publicaremos uma nova versão com data '
          'de atualização. Mudanças relevantes serão apresentadas novamente '
          'para aceite do responsável.',
    ),
    LegalSection(
      heading: '10. Contato',
      body:
          'Dúvidas sobre esta política e sobre seus dados podem ser enviadas '
          'pelos canais de suporte do Ninho. Os canais oficiais serão '
          'informados aqui após a revisão de produto e jurídico.',
    ),
  ],
);

final List<LegalDocument> legalDocuments = <LegalDocument>[
  termsOfUse,
  privacyPolicy,
];

LegalDocument? findLegalDocument(String id) {
  for (final document in legalDocuments) {
    if (document.id == id) return document;
  }
  return null;
}
