# Aether

**Aether** é um diário reflexivo que utiliza inteligência artificial (**Nyx**) para auxiliar no seu processo de autoconhecimento. O aplicativo combina **Cyber-Minimalismo Etéreo** (vidro fosco, dark mode natural e partículas 3D) a uma arquitetura limpa em **Flutter**.

## O Que É
Aether te acompanha ao longo das semanas, lendo a entrelinha dos seus desabafos e construindo o seu "Arquivo Akáshico", onde cada sessão de conversa gera pontuações sobre as energias transmitidas (emoções) e organiza o emaranhado da sua mente em pequenos tópicos concisos e acionáveis, disponíveis nativamente via um painel unificado (Dashboard).

## Detalhes Técnicos Oficiais

Toda a arquitetura do aplicativo, regras de design e modelo do Firestore estão documentados dentro de `/docs`:
- `ARCHITECTURE.md`: O mapa central de código, camadas, injeção de Providers, Mock objects (extintos) e referências ao núcleo atualizado.
- `DATABASE_SCHEMA.md`: Fonte de verdade inquestionável de como os dados são organizados no escopo Serverless (Cloud Firestore). Nenhuma refatoração do lado do código deve divergir deste arquivo.
- `DESIGN_SYSTEM_RULES.md`: Manifesto do sistema visual baseado em Bento Grid e Dark mode nativo.

## Build e Testes
Certifique-se sempre de passar pelos crivos nativos utilizando o Terminal na raiz e não commitar Warnings gerados pela CLI do Dart ou Arquivos "desconectados" (mock files obsoletos).
```bash
flutter analyze
flutter test
```

## Configuração Local

O repositório contém somente placeholders Firebase. Configure seu próprio projeto antes de executar:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
flutter run --dart-define=AETHER_API_URL=http://localhost:8000
```

Para builds publicados, injete `AETHER_API_URL` pelo ambiente privado de CI. Nunca versione configuração do Firebase de produção, `.env`, service accounts ou credenciais de assinatura.

O arquivo Android não configura assinatura de release. Forneça keystore e propriedades somente pelo ambiente local/CI.

## Licença

Distribuído sob a licença MIT. Consulte `LICENSE`.
