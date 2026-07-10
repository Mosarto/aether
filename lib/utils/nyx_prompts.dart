import 'dart:math';

/// Rotating prompt + CTA pairs for the dashboard orb section.
///
/// Each entry is a (question, button_label) tuple designed to
/// provoke curiosity and drive taps into the Nyx chat.
const _promptPairs = <(String, String)>[
  (
    'Qual foi o pensamento que mais pesou na sua mente hoje?',
    'Desabafe com a Nyx',
  ),
  ('O que tá te tirando do eixo agora?', 'Fala pra Nyx'),
  ('Tem algo que você não contou pra ninguém hoje?', 'Abra o canal'),
  ('Se o universo te ouvisse agora, o que diria?', 'Diga pra Nyx'),
  ('Qual padrão você tá repetindo sem perceber?', 'Descubra com a Nyx'),
  ('O que tá consumindo sua energia hoje?', 'Converse com a Nyx'),
  ('Você tá fugindo de algo ou caminhando pra algo?', 'Reflita com a Nyx'),
  ('Qual verdade você tá evitando?', 'Encare com a Nyx'),
  ('O que a sua intuição tá tentando dizer?', 'Ouça com a Nyx'),
  ('Qual emoção tá dominando seu campo agora?', 'Explore com a Nyx'),
  ('Se você pudesse mudar uma coisa hoje, qual seria?', 'Fale com a Nyx'),
  ('O que te deixou inquieto nas últimas horas?', 'Compartilhe com a Nyx'),
  ('Tá sentindo que algo precisa mudar?', 'Entenda com a Nyx'),
  ('Qual pensamento não te larga?', 'Libere com a Nyx'),
  ('O que você precisa ouvir agora?', 'Pergunte à Nyx'),
  ('Como tá sua frequência nesse momento?', 'Sintonize com a Nyx'),
  ('O que te prendeu no piloto automático?', 'Desperte com a Nyx'),
  ('Tem algo que você sabe mas não quer aceitar?', 'Confronte com a Nyx'),
  ('Qual foi o momento mais real do seu dia?', 'Reviva com a Nyx'),
  ('O que tá entre você e seu próximo passo?', 'Desbloqueie com a Nyx'),
];

/// Returns a random (prompt, cta) pair.
(String, String) randomNyxPrompt() =>
    _promptPairs[Random().nextInt(_promptPairs.length)];
