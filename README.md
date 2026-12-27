# Euclides — Eras Axiomáticas (Godot 4)

Jogo exploratório em **Godot 4.3+** onde você descobre e demonstra toda a **Geometria Euclidiana Plana** — do vazio absoluto até Tales, Pitágoras e a Circunferência — enfrentando o **Rigor** e guiado sob demanda por **Axiom**.

- **Jogar online (GitHub Pages):** https://kastikas.github.io/euclides-godot/

## O que está incluído
- **Abertura Gênesis** (`scenes/genesis.tscn`) — vazio → ponto A → ponto B → reta infinita (estritamente dentro da Era I).
- **5 Eras Axiomáticas completas + Sandbox Livre** (`scripts/era_data.gd`, `scripts/era_board.gd`):
  - **Era I — Incidência:** Axioma 1, Def. Interseção, Axioma 2, Prop. 1.1.2 (Retas Concorrentes), Ex. 1.2.2a (3 retas distintas) e Muro I.
  - **Era II — Ordem:** Axiomas 3–5, Segmento, Semirreta, Separação do Plano (Axioma 6), Teorema de Pasch e Muro II.
  - **Era III — Congruência:** Compasso/Círculo, Triângulo Equilátero (I.1), Ponto Médio e Mediatriz (I.10), Bissetriz (I.9), Perpendicular, Ângulo Externo e Muro III.
  - **Era IV — Paralelas:** 5º Postulado (Axioma 15), Soma dos Ângulos = 180°, Quadrado (I.46), Teorema de Pitágoras (I.47) e Muro IV.
  - **Era V — Continuidade:** Arquimedes, Princípio da Interseção, Teorema de Tales, Ângulo inscrito no semicírculo e Epílogo.
- **Modo Demonstração contra Rigor** (`scripts/proof_engine.gd`) — drop-down esquerdo fica **vermelho** com ícones vetoriais (`scripts/geo_icon.gd`).
- **Códice completo** (`scripts/codex_data.gd`) — 32 registros com filtros por Era, modo Estudo opcional e **Créditos / Fontes**.
- **Áudio procedural de piano sem estática** (`scripts/audio_synth.gd`) — notas pré-renderizadas em `AudioStreamWAV` (16-bit PCM).
- **Atmosfera:** brilho radial de "lâmpada quase acendendo" conforme você se aproxima de uma descoberta + salvamento automático (`user://euclides_save.json`).

## Como abrir e exportar no Godot 4.3+
1. Importe `project.godot` no **Godot 4.3** (ou superior) e pressione **F5**.
2. Para exportar para Web: **Projeto → Exportar… → Web (`docs/index.html`)**.
3. As referências bibliográficas (CC BY-SA / Domínio Público / acadêmicas) estão listadas em [`references/FONTES.md`](references/FONTES.md) — os PDFs locais ficam fora do repositório (`.gitignore`).
