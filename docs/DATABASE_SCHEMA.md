# Aether: Arquitetura e Lógica do Banco de Dados (Firestore)

> **📌 FONTE DE VERDADE** — Este documento é o contrato oficial do schema.
> Código e documentação devem seguir exatamente os caminhos e campos aqui descritos.

Este documento descreve a estrutura atual do banco de dados (Cloud Firestore), os modelos de dados associados e a lógica de como os dados fluem dentro do aplicativo Aether.

## 1. Estrutura de Coleções (Schema)

Toda a arquitetura de dados do Aether gira em torno da coleção raiz `users`. Cada usuário autenticado (seja via e-mail, Google, Apple ou Anônimo) possui um documento único onde seus sub-dados estão organizados.

### Visão Geral da Árvore:
```text
users/
└── {uid}/                           (Documento do Usuário: UserModel)
    ├── settings/
    │   └── preferences              (Documento: SettingsModel)
    ├── tracker/
    │   └── stats                    (Documento: UserTracker)
    ├── summaries/
    │   └── {summaryId}              (Documentos soltos: Registros Akáshicos)
    └── chat_sessions/
        └── {sessionId}/             (Documento: ChatSession)
            └── messages/
                └── {messageId}      (Documentos soltos: ChatMessage)
```

---

## 2. Modelos de Dados e Coleções em Detalhe

### 2.1. Usuário (`UserModel`)
- **Caminho:** `users/{uid}`
- **Descrição:** Armazena o perfil base do usuário e metadados vitais de sessão/sistema.
- **Campos Principais:**
  - `uid` (String): ID único do Firebase Auth.
  - `email`, `displayName`, `photoURL` (String?): Dados de perfil.
  - `onboardingCompleted` (bool): Define se o usuário já passou pelo fluxo inicial.
  - `isAnonymous` (bool): Se o usuário está usando o Modo Convidado.
  - `fcmToken` (String?): Token para Push Notifications (Firebase Cloud Messaging).
  - `createdAt`, `updatedAt` (Timestamp): Controle de tempo.

### 2.2. Configurações (`SettingsModel`)
- **Caminho:** `users/{uid}/settings/preferences`
- **Descrição:** Preferências do app, permitindo sincronização em tempo real entre dispositivos.
- **Lógica:** Implementado com um `StreamBuilder` ou `Provider` que escuta esse documento para atualizar o tema e push notifications em tempo real.
- **Campos Principais:**
  - `theme` (String): O tema preferido (ex: `cyber_ethereal`, `nova`).
  - `notifications_reflection` (bool): Avisos diários de reflexão.
  - `notifications_cosmic_tips` (bool): Dicas cósmicas de IA sobre o seu perfil.
  - `privacy_anonymous_ai` (bool): IA anônima de leitura.
  - `privacy_cloud_sync` (bool): Backup de informações na Conta em nuvem.
### 2.3. Rastreador de Hábitos (`UserTracker`)
- **Caminho:** `users/{uid}/tracker/stats` ← Código: `TrackerRepository._trackerRef()`
- **Descrição:** Controla o sistema de engajamento diário e consistência do usuário.
- **Lógica de Check-in (`TrackerRepository`):**
  - Todo dia, ao abrir o app (no `app_screen.dart`), o método `checkIn()` é acionado.
  - O sistema verifica se o usuário já fez check-in hoje. Se não, ele adiciona o dia na lista de `checkInDates`.
  - **Cálculo de Streak (Cometa):** O pacote recalcula `currentStreak` iterando de trás pra frente a partir de hoje. Se o dia anterior contiver um check-in, o streak sobe. Acaba assim que um buraco é encontrado.
- **Campos Principais:**
  - `currentStreak` (int): A sequência ininterrupta atual de dias que o usuário abriu o app.
  - `longestStreak` (int): Maior sequência histórica.
  - `checkInDates` (List<Timestamp>): Array contendo todas as datas exatas em que o usuário usou o app. (Usado para popular o Gráfico do Dashboard).

### 2.4. Sessões de Chat (`ChatSession`)
- **Caminho:** `users/{uid}/chat_sessions/{sessionId}` ← Código: `ChatRepository._userChats()`
- **Descrição:** Representa uma conversa individual com a IA (Nyx). Uma mesma sessão agrupa um tema ou momento.
- **Campos Principais:**
  - `id` (String): Gerado automaticamente pelo Firestore.
  - `title` (String?): Pode ser gerado automaticamente pela IA com base nas primeiras mensagens.
  - `startedAt`, `lastMessageAt` (Timestamp).

### 2.5. Mensagens do Chat (`ChatMessage`)
- **Caminho:** `users/{uid}/chat_sessions/{sessionId}/messages/{messageId}` ← Código: `ChatRepository.addMessage()`
- **Descrição:** As mensagens trocadas dentro de uma sessão de chat.
- **Campos Principais:**
  - `id` (String).
  - `role` (String): `"user"`, `"ai"`, ou `"system"`.
  - `content` (String): O corpo da mensagem.
  - `timestamp` (Timestamp): Usado para ordenar o chat (Geralmente no `Stream` pedimos `orderBy('timestamp')`).

### 2.6. Arquivos Akáshicos (`AkashicRecord` / Summaries)
- **Caminho:** `users/{uid}/summaries/{summaryId}` ← Código: `SummaryRepository`, Modelo: `AkashicRecord`
- **Descrição:** Resumos ou "insights" gerados pela IA após uma interação profunda. Eles aparecem no Dashboard (Bento Grid) e na `HistoryView`.
- **Lógica (`SummaryRepository` & `ChatProvider`):** 
  - Quando o usuário manda uma mensagem reflexiva no chat, o `ChatProvider` simula uma resposta da IA e, subsequentemente, **salva automaticamente** um resumo dessa interação nesta coleção.
- **Campos Principais:**
  - `title` (String).
  - `snippet` (String): Um resumo da abstração de pensamento.
  - `tags` (List<String>): Tags emocionais geradas pela IA (ex: `"Catarse"`, `"Clareza"`) que definem a cor e a categorização.
  - `date` (Timestamp).

---

## 3. Estado e Lógica da Aplicação (App Flow)

Para evitar vazamento de memória e garantir que a UI reflita a nuvem instantaneamente, utilizamos a seguinte arquitetura de consumo de dados:

1. **Repositórios (Repositories):** Classes (`ChatRepository`, `TrackerRepository`, `AuthService`) que encapsulam chamadas cruas ao `FirebaseFirestore.instance`. A UI nunca chama o Firebase diretamente.
2. **Provedores de Estado (Providers):** Classes que herdam de `ChangeNotifier` (como o `ChatProvider`). 
   - Ao invés de fazer a UI sofrer renderizando o banco de dados diretamente, o `ChatProvider` escuta o Firestore em *background*, atualiza uma lista de mensagens na memória (`List<ChatMessage>`) e chama `notifyListeners()`.
   - A UI (ex: `ReflectionChatScreen`) só escuta esse Provider, mantendo a tela rápida e a animação de scroll perfeita.
3. **Conexões Streams:** Telas de relatório (ex: *HistoryView* ou *Configurações*) utilizam `StreamBuilder`. Se o usuário alterar algo em outro aparelho ou se a IA processar um resumo no backend, a interface do usuário reage instantaneamente atualizando os Cards Akáshicos na tela, sem recarregar a página.

---

## 4. O Que Falta Conectar com o Servidor (Futuro)?

Embora o banco de dados cru suporte tudo, as seguintes lógicas precisarão acontecer via **Firebase Cloud Functions** ou **Backend dedicado** para gerar valor real, substituindo os *Mocks* e *Delays* locais atuais:

1. **Chat com Inteligência Real:** No `ChatProvider`, ao invez de um `Future.delayed`, chamaremos a API do Gemini ou OpenAI enviando as mensagens anteriores para obter contexto e escrever novas mensagens como `role: 'ai'` no banco.
2. **Geração Real de Títulos Akáshicos:** As funções de nuvem precisarão escutar a criação de novas mensagens de chat. Após X mensagens, a própria Nuvem lê a conversa, sumariza, tira as `tags` e salva o objeto na coleção `summaries`.
3. **Notificações:** O `NotificationService` guarda o `fcmToken`. Será necessário um *Cron Job* no backend escutando os `checkInDates` (Tracker) para enviar uma notificação "Sua Jornada o aguarda" para quem não abriu o app no dia.
