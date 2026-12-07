# 🐺 Attack Farm — A Última Fazenda

> *Sobreviva à noite. Proteja o que ainda resta.*

Jogo 2D top-down de sobrevivência feito em **Godot 4**, inspirado no livro **_Eu Sou a Lenda_**, de Richard Matheson.

Uma epidemia devastou a região. Um fazendeiro isolado transformou sua propriedade no último refúgio dos animais sadios. De dia, ele percorre o campo atrás de ovelhas perdidas. À noite, tranca o celeiro e enfrenta ondas de lobos infectados que ficam maiores a cada ataque.

🌐 **Site do jogo:** https://amtf1.github.io/attack-farm/
⬇️ **Download (Windows):** [Releases](https://github.com/amtf1/attack-farm/releases/latest)

![Gameplay à noite](docs/img/noite.png)

---

## 🎮 Como jogar

| Ação | Controle |
|---|---|
| Mover | **W A S D** |
| Mirar | **Mouse** |
| Atacar | **Clique esquerdo** |
| Equipar facão | **1** |
| Equipar pistola | **2** |
| Negociar com o comerciante | **E** |

### O ciclo

- ☀️ **Dia:** encontre as ovelhas no campo e leve-as até a porta do celeiro. Cada ovelha salva vale **2 lãs** e produz **+1 lã** a cada manhã.
- 🌙 **Noite:** o celeiro fecha e os lobos atacam pelos quatro lados. Mate todos para o dia amanhecer. Vida e celeiro se recuperam de manhã.
- 💰 **Comerciante:** a cada 5 noites, um comerciante misterioso aparece perto do celeiro. Troque **3 lãs por 8 balas**.
- 💀 **Fim de jogo:** se o fazendeiro morrer **ou** se o celeiro for destruído.
- 🏆 **Objetivo:** sobreviver ao maior número de noites possível.

---

## ⚔️ Armas e inimigos

| Arma | Dano | Intervalo | Observação |
|---|---|---|---|
| Facão | 25 | 0,6 s | Ilimitado, corpo a corpo |
| Pistola | 20 | 0,4 s | 24 balas iniciais; mais com o comerciante |

| Personagem | Vida | Comportamento |
|---|---|---|
| Lobo infectado | 50 | Ataca o celeiro em bando (10 por mordida) e persegue o jogador quando ele se aproxima |
| Ovelha | — | Vaga pelo campo; segue o jogador quando ele chega perto; foge ao anoitecer |
| Comerciante | — | Aparece a cada 5 noites e troca lã por munição |

---

## 🛠️ Sistemas implementados

- Menu inicial com tela de "Como jogar"
- Movimentação top-down com câmera suave, colisão nos pés e ordenação de profundidade (**Y-Sort**)
- Ciclo de **dia e noite** com transição de cor, música própria para cada fase e celeiro que abre e fecha
- Resgate de ovelhas com máquina de estados (**vagando → seguindo → resgatada**)
- Economia de **lã** e **comerciante** a cada 5 noites
- Combate **corpo a corpo** (facão animado) e **à distância** (pistola com munição), mirando com o mouse
- Inimigos que se espalham ao redor do celeiro, escolhem o alvo e atacam
- Ondas crescentes a partir de quatro pontos de surgimento
- Animação procedural de movimento (balanço ao andar)
- **HUD** com vida, arma, munição, lã, ovelhas salvas e fase do dia
- Efeitos sonoros e tela de fim de jogo com reinício e volta ao menu

### Arquitetura

O projeto segue a ideia de **cenas reutilizáveis** e **baixo acoplamento**: os sistemas se comunicam por **sinais**. O `DayNightManager` avisa quando amanhece ou anoitece, e cada sistema (ondas, ovelhas, comerciante, música, celeiro, HUD) decide o que fazer. O jogador e o celeiro apenas avisam quando caem, e a cena `GameOver` encerra a partida. Jogador, celeiro e inimigos compartilham a mesma função `levar_dano()`, então qualquer ataque funciona em qualquer alvo.

```
World (Node2D, Y-Sort)
├── Ground           → chão em tiles
├── celeiro          → vida, porta (abre/fecha) e área de resgate
├── SpawnPoints      → 4 pontos de surgimento
├── Player           → movimento, vida, facão e pistola
├── DayNightManager  → ciclo, recuperação matinal e comerciante
├── WaveManager      → noites de lobos
├── OvelhaSpawner    → ovelhas a cada dia
├── Musica           → trilha de dia e de noite
├── HUD              → interface
└── GameOver         → fim de partida
```

---

## 🚀 Rodando o projeto

1. Instale o [Godot 4](https://godotengine.org/download).
2. Clone o repositório:
   ```bash
   git clone https://github.com/amtf1/attack-farm.git
   ```
3. No Godot, clique em **Importar** e selecione o arquivo `project.godot`.
4. Aperte **F5** para jogar.

---

## 📁 Estrutura de pastas

```
assets/   sprites desenhados à mão, tiles e áudio
scenes/   cenas do Godot (menu, world, player, celeiro, inimigo, ovelha, comerciante, HUD, game over)
scripts/  scripts em GDScript
docs/     site do jogo (GitHub Pages)
```

---

## 🗺️ Próximos passos

- Exploração da floresta gerada por regiões
- Outras espécies de animais (galinha, vaca)
- Barricadas e armadilhas
- Mais tipos de inimigos

---

## 🎨 Créditos

- **Desenvolvimento, game design e arte:** Anthony Figarella
  Todos os personagens, cenários e interface foram desenhados à mão pelo autor no Photoshop.
- **Música:** "Pack música de Horror / Suspenso / Terror 2023", por Kebjdart (itch.io), livre de copyright com créditos — https://chevee.itch.io/pack-msica-de-horror-suspenso-terror-2023
- **Música:** "Negocio Simple Música", por negociosimplepy (itch.io) — https://negociosimplepy.itch.io/negocio-simple-musica
- **Engine:** [Godot Engine 4](https://godotengine.org)

---

Trabalho acadêmico · Sistemas de Informação · Universidade do Estado do Amazonas (UEA) · 2026
