# Euclides — Eras Axiomáticas (Godot 4)

Protótipo jogável em **Godot 4.3+** (renderizador `GL Compatibility`, pronto para Desktop, Android e Web).

## Como abrir e rodar
1. Baixe e abra o **Godot 4.3** (ou superior).
2. Clique em **Importar** e selecione o arquivo `project.godot` desta pasta.
3. Pressione **F5** para rodar — o jogo começa direto na abertura **Gênesis** (vazio → ponto A → ponto B → reta infinita → círculos → triângulo I.1) e depois transita para o **Tabuleiro das Eras Axiomáticas**.

## Estrutura do projeto
- `scenes/genesis.tscn` + `scripts/genesis.gd` — Abertura sensorial (vazio, partículas, ondas e áudio procedural).
- `scenes/era_board.tscn` + `scripts/era_board.gd` — Tabuleiro interativo com *snap* automático em pontos/interseções, *ghost preview*, *Drag Test* animado, Muros Axiomáticos e modo Sandbox.
- `scripts/geo_engine.gd` — Motor geométrico paramétrico (DAG) em GDScript puro.
- `scripts/stages.gd` — Fases das Eras I a IV (Incidência, Ordem, Congruência e Paralelas) + verificadores.
- `scripts/audio_synth.gd` — Autoload de áudio procedural (`AudioStreamGenerator`), sem arquivos externos de som.

## Compilação / Exportação (quando quiser)
No Godot, vá em **Projeto → Exportar…**, baixe os *Export Templates* da sua versão e adicione o preset desejado (**Windows/Linux/macOS**, **Android** ou **Web**).
