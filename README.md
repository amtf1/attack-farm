# 🐺 Attack Farm — A Última Fazenda

> *Sobreviva à noite. Proteja o que ainda resta.*

Jogo 2D top-down de sobrevivência feito em **Godot 4**, inspirado no livro **_Eu Sou a Lenda_**, de Richard Matheson.

Uma epidemia devastou a região. Um fazendeiro isolado defende o seu celeiro, o último refúgio dos animais sadios, contra ondas de lobos infectados que ficam maiores a cada ataque. Assim como Robert Neville no livro, ele está sozinho, cercado e precisa resistir o máximo que puder.

---

## 🎮 Como jogar

| Ação | Controle |
|---|---|
| Mover | **W A S D** |
| Mirar | **Mouse** |
| Atacar | **Clique esquerdo** |
| Equipar facão | **1** |
| Equipar pistola | **2** |

### Regras

- Os lobos surgem pelos **quatro lados** da fazenda e vão direto para o **celeiro**.
- Se o fazendeiro chegar perto, eles largam o celeiro e **vêm atrás dele**.
- Cada nova **onda** traz mais inimigos que a anterior.
- O **facão** não gasta nada, mas obriga a lutar de perto. A **pistola** acerta de longe, mas tem munição limitada.
- **Fim de jogo:** se o fazendeiro morrer **ou** se o celeiro for destruído.
- **Objetivo:** chegar à maior onda possível.

---

## ⚔️ Armas

| Arma | Dano | Intervalo | Observação |
|---|---|---|---|
| Facão | 25 | 0,6 s | Ilimitado, corpo a corpo |
| Pistola | 20 | 0,4 s | 24 balas iniciais |

| Inimigo | Vida | Dano | Comportamento |
|---|---|---|---|
| Lobo infectado | 50 | 10 por mordida | Ataca o celeiro; persegue o jogador quando ele se aproxima |

---

## 🛠️ Sistemas implementados

- Movimentação top-down com câmera suave e colisão nos pés do personagem
- Ordenação de profundidade (**Y-Sort**): personagens passam atrás ou na frente do celeiro conforme a posição
- Sistema de vida do jogador e do celeiro, comunicado por **sinais**
- Invencibilidade breve e feedback visual ao levar dano
- Inimigos que escolhem o alvo (celeiro ou jogador), viram na direção do movimento e atacam
- Combate corpo a corpo com facão, mirando com o mouse
- Combate à distância com pistola, munição e troca de armas
- Ondas de inimigos crescentes, saindo de quatro pontos de surgimento
- Tela de fim de jogo com motivo da derrota, onda alcançada e reinício

### Arquitetura

O projeto segue a ideia de **cenas reutilizáveis** e **baixo acoplamento**. O jogador e o celeiro não sabem que existe uma tela de fim de jogo: eles apenas emitem sinais (`jogador_morreu`, `celeiro_derrubado`), e a cena `GameOver` decide o que fazer. Jogador, celeiro e inimigos compartilham a mesma função `levar_dano()`, então qualquer ataque funciona em qualquer alvo.

```
World (Node2D, Y-Sort)
├── Ground (TileMapLayer)
├── celeiro          → vida + sinal celeiro_derrubado
├── SpawnPoints      → 4 marcadores (cima, baixo, esquerda, direita)
├── Player           → movimento, vida, facão, pistola
├── WaveManager      → cria as ondas de inimigos
└── GameOver         → escuta os sinais e encerra a partida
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

Ou baixe a versão pronta para Windows na aba **[Releases](https://github.com/amtf1/attack-farm/releases)**.

---

## 📁 Estrutura de pastas

```
assets/
├── characters/   sprites do fazendeiro e do lobo
└── environment/  celeiro e grama
scenes/           cenas do Godot (world, player, celeiro, inimigo, bala, game over)
scripts/          scripts em GDScript
```

---

## 🗺️ Próximos passos

- Ciclo de dia e noite (exploração de dia, ataques à noite)
- Resgate de animais (galinha, vaca, ovelha) e armazenamento no celeiro
- Barricadas e armadilhas
- Floresta gerada por regiões e comerciante misterioso
- HUD com vida, munição e arma atual

---

## 🎨 Créditos

- **Desenvolvimento, game design e arte:** Anthony Figarella
  Todos os sprites (fazendeiro, lobo, celeiro e grama) foram desenhados à mão pelo autor no Photoshop.
- **Engine:** [Godot Engine 4](https://godotengine.org)
- **Uso de IA:** ferramentas de IA (Claude) foram usadas como apoio no aprendizado da Godot e na escrita de parte dos scripts, com autorização do professor.

---

Trabalho acadêmico · Sistemas de Informação · Universidade do Estado do Amazonas (UEA) · 2026
