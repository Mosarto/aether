# Design System: Cyber-Minimalismo Etéreo

Este projeto, **Aether**, segue estritamente a diretiva visual **Cyber-Minimalismo Etéreo** estruturada em formato **Bento Grid**. Estas são as regras de ouro para criação de qualquer interface, componente ou tela neste aplicativo.

---

## 1. O Conceito

A estética descarta as luzes neon densas do cyberpunk tradicional em favor de uma pegada mais **mística e imaterial** (como pó estelar, auroras e plasma suave). O clima geral deve evocar um "santuário cósmico e calmo" onde a IA **Nyx** age como uma conselheira espiritual/celestial. A organização das informações é feita dentro de blocos bem delineados e simétricos (Bento Grid), evitando confusão visual e trazendo modernidade máxima.

---

## 2. Paleta de Cores (Cores Regra Dourada)

- **Fundo Principal (Background)**: `#07080A` (Near Black) ou `#0B0C10` (Dark SpaceBlue). Nunca usar preto sólido `#000000`.
- **Containers/Bento Cards**: Fundo semitransparente em tons escuros (ex: `#12141A` a `60% de opacidade`) aliado a um efeito _Glassmorphism_ constante (BackdropFilter).
- **Acentos Luminosos (Ethereal Glow)**:
  - Primário (Stardust/Pale Gold): `#E6D5B8`. Usado para realces acolhedores, ações primárias e brilhos de estado selecionado.
  - Secundário (Ethereal Cyan): `#7DE2D1`. Usado para elementos ligados à inteligência da IA, avatares ou insights analíticos.
- **Bordas**: Todas as Bento Cards devem possuir uma borda de contraste muito sutil, como `Branco puro a 5% de opacidade`, com 1px de espessura. Isso traz delimitação elegante e física para os cards.
- **Textos**:
  - Títulos: Branco Puro (`#FFFFFF`) ou quase puro (`#F5F5F7`).
  - Corpos de Texto: Ethereal Gray (`#A0AAB2`). Nunca cinzas quentes/sujos.

---

## 3. Tipografia (Clean & Geometria Espacial)

- **Fontes**:
  - `Plus Jakarta Sans` ou `Inter` para leituras de corpo de texto.
  - `Space Grotesk` para números, gráficos (Frequência) e labels pequenos, trazendo um toque técnico de navegação "Sci-Fi elegante".
- Devem ter anti-aliasing perfeito e tamanhos condizentes, sempre respeitando hierarquia de Títulos (H1, H2) sobre textos secundários.

---

## 4. Iconografia (Phosphor Icons — OBRIGATÓRIO)

> **REGRA ABSOLUTA**: Todos os ícones do projeto DEVEM usar a biblioteca `phosphoricons_flutter`. É **PROIBIDO** usar `Icons.*` (Material Icons) em qualquer componente, tela ou widget.

- **Pacote**: `phosphor_flutter` (pub.dev)
- **Importação**: `import 'package:phosphor_flutter/phosphor_flutter.dart';`
- **Uso**: `PhosphorIcons.sparkleFill`, `PhosphorIcons.brain`, `PhosphorIcons.heartBold`, etc.
- **Estilo Preferido**: Usar variantes `Bold` ou `Fill` para ícones de destaque, `Light` ou `Thin` para ícones secundários e navegacionais. A linha fina dos Phosphor Icons complementa a estética etérea.
- **Tamanhos Padrão**:
  - Header/Navegação: `20px`
  - Cards/Chips: `16px`
  - Herói/Destaque: `24px`

---

## 5. Estrutura Bento Grid (A Arquitetura Visual)

Inspirado nas lancheiras japonesas (bento boxes), a interface é dividida em compartimentos modulares que se encaixam perfeitamente em um grid.

### 5.1 Princípios Fundamentais

| Princípio | Regra |
|-----------|-------|
| **Modularidade** | Todo conteúdo fica dentro de cards independentes com fundos próprios |
| **Hierarquia Visual** | Blocos maiores = informação principal. Blocos menores = métricas rápidas |
| **Gaps Uniformes** | Espaçamento entre cards rigorosamente igual: **16px** (fixo, inegociável) |
| **Bordas Arredondadas** | Todos os cards: **24px**. Botões internos: 16px ou `StadiumBorder` |
| **Responsividade** | Blocos independentes empilham vertical no mobile sem quebrar a lógica |

### 5.2 Hierarquia de Blocos

```
┌───────────────────────────────┐
│       BLOCO HERÓI (2x2)       │   ← Foco principal / CTA / Orbe
├───────────────┬───────────────┤
│  Médio (2x1)  │  Médio (1x2)  │   ← Informações secundárias
├───────┬───────┼───────────────┤
│ 1x1   │  1x1  │   Médio (2x1) │   ← Métricas rápidas / chips
└───────┴───────┴───────────────┘
```

- **Bloco Herói (2x2 ou 2x1)**: Informação mais crucial. Posicionamento superior ou centralizado.
- **Blocos Médios (2x1 ou 1x2)**: Complementam o herói. Recursos, gráficos, navegação.
- **Blocos Mínimos (1x1)**: Consumo ultrarrápido — números, ícones de status, chips.
- **Regra de Contraste**: Alternar entre blocos visuais (ícones/gráficos) e textuais para evitar fadiga.

### 5.3 Gaps e Padding

- **Gaps (Espaço Externo)**: `16px` entre todos os cards (horizontal e vertical). Sem exceção.
- **Padding (Espaço Interno)**: Mínimo `16px`, recomendado `20px` a `24px`. O conteúdo **NUNCA** encosta na borda do card.
- **Margem da tela**: `16px` horizontal para todos os grids.

### 5.4 Estilização dos Cards

Cada card Bento segue esta receita visual:

```dart
Container(
  decoration: BoxDecoration(
    color: const Color(0xff12141a).withValues(alpha: 0.6),  // 60% opacity
    borderRadius: BorderRadius.circular(24),                 // Mandatory 24px
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.05),           // 5% white border
      width: 1,
    ),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),     // Glassmorphism
      child: Padding(
        padding: const EdgeInsets.all(20),                    // Inner breathing
        child: content,
      ),
    ),
  ),
)
```

### 5.5 Responsividade (Mobile)

- No mobile, o grid empilha em coluna única (ou duas colunas para blocos 1x1).
- O **Bloco Herói** é sempre o primeiro a aparecer no topo.
- Ordem de empilhamento deve fazer sentido narrativo (mais importante → menos importante).

---

## 6. Micro-Interações e Efeitos Especiais (UX Sensorial)

- **Glassmorphism**: Blur (`sigmaX: 12, sigmaY: 12`). Nunca fazer desfoque "sujo"; deve parecer vidro fumê limpo sobre o cosmos.
- **Animações Fluidas (Breath/Pulse)**: Elementos heróis (O Orb Celestial, Botões Primários) devem possuir respiração (pumping/scaling mínimo) para que pareçam vivos orgânicos sintéticos. Não há "tretas" e snaps secos. Use `flutter_animate` com durações de `800ms` a `1200ms`.
- **Entrada em Cascata (Staggered)**: As páginas jamais devem "piscar" na tela. Todos os cards do Bento Grid devem surgir deslizando de baixo de forma não-sincronizada (stagger fade-slide-up com `100ms` de intervalo entre blocos).
- **Sombra Brilhosa (GlowBox)**: Botões como o "Desabafe com a luz..." possuem gradientes difusos (Blur de ~20px) espalhados para fora simulando radiação eletromagnética celestial.
- **Haptic Feedback Sincronizado**: Usar toques suaves (`lightImpact()`) no motor háptico sempre que o usuário deslizar carrosséis ou focar no Orb, ancorando a UI Etérea no meio físico.
- **Press Scale**: Cards e chips devem comprimir levemente ao toque (`AnimatedScale` de `0.95` a `0.98` em `150ms`).

---

## 7. Identidade da IA

- **Nome**: **Nyx** (a entidade celestial por trás do app).
- **Representação Visual**: O Celestial Orb (Sentinel Orb no header).
- **Tom de Voz**: Calmo, contemplativo, sábio. Nunca robótico ou agressivo.

---

## REGRA DE OURO DA INTERFACE

> "A interface deve refletir paz, tecnologia avançada e contemplação. Se em algum momento a UI se parecer com um Dashboard B2B agressivo ou com um fliperama Cyberpunk distópico, **estamos fora do caminho**."
