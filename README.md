# Extrema Aventura e Grandes Desafios

Jogo de Roblox com dez modos, todos acessados por portais no lobby:

- **Arena (Cemitério Maldito)**: ondas com zumbis (entre eles os fortões Coveiro, Brutamontes e Cavaleiro), esqueletos guerreiros e arqueiros, fantasmas (somem e reaparecem atrás do jogador), cabeças de abóbora voadoras, e 10 chefões: Rei Abóbora (onda 2), Açougueiro (3), Rei Zumbi (5), Rainha Aranha (7), General Caveira (8), SEU 67 (10), Necromante (13), ROBÔ 42 (15), Golem de Lava (17), 67 e 42 juntos (20) e Titã do Apocalipse (25). Números em `MonstroConfig`, aparência em `MonstroBuilder`, poderes em `ChefePoderes`, animação em `MonstroFX`.
- **Grande Circuito**: corrida de 3 voltas com 8 karts (robôs completam), armas, caixas de itens, rampas e escadas; dá para correr de kart, skate ou bicicleta.
- **Arena de Destruição**: 3 minutos, 8 karts, ganha quem destruir mais.
- **Vila dos Lanchinhos**: compre lanchinhos na esteira, ganhe moedas por segundo, roube dos vizinhos e evolua a casa até o nível 100.
- **Mansão do 67**: 8 andares temáticos (hospital, escola, circo, estufa, laboratório, trono...), 3 sótãos, elevador (liga com o fusível), poço e bueiro com jacarés, ratazanas, tentáculos e a Mãe do Esgoto. Tem cerca de 80 armadilhas sorteadas por rodada (espinhos, urso, lâmina, fio de dardos, fogo, livros) e a **Biblioteca Maldita**: labirinto de estantes sorteado, com passagens secretas, onde o Boneco e a Boneca de asas de morcego perseguem o jogador. Quatro jeitos de fugir: 7 fichas, túnel, portão da garagem ou montar o carro com 7 peças. Scripts: `TerrorManager` (rodada), `MansaoCarro`, `MansaoElevador`, `MansaoEsgoto`, `MansaoMonstros`, `MansaoArmadilhas`, `MansaoBiblioteca`, `BonecosAsa` (desenho dos bonecos), `BibliotecaClient` (animação) e `MansaoEstado` (dados em comum).
- **Labirinto do Medo**: labirinto sorteado a cada rodada, 8 bichos, armadilhas de susto e 3 vidas.
- **Naves de Combate**: até 4 naves numa arena no espaço; robôs ocupam as vagas livres.
- **Futebol**: 3 contra 3, até 5 pessoas; robôs completam os times.
- **Obby Radical**: portal direto para as 5 etapas do obby do presídio, sem o labirinto.
- **Fuga do Presídio**: o modo mais difícil: labirinto com 10 guardas, alarmes a laser e 5 cartões, obby em 4 etapas e sala dos robôs a laser.

O lobby também tem a Loja Sombria (personagens de terror), a roleta grátis, a roleta premium e os códigos de presente. Eventos acontecem sozinhos a cada 4 minutos.

## Arquivos

- `extrema-aventura.rbxl`: cópia antiga do jogo (18/12/2026, antes das pistas novas, do cemitério e da mansão grande). A versão atual fica salva no Roblox.
- `src/`: cópia dos scripts em texto, para ler e comparar versões. O jogo usa os scripts que estão salvos no Roblox.
- `src/ferramentas/construir_novidades.lua`: monta no mapa os portais novos, a Loja Sombria, as roletas, a arena das naves e o labirinto.
- `src/ferramentas/construir_cemiterio.lua`: monta o cemitério dentro de `workspace.Arena` (pode rodar de novo).
- `src/ferramentas/construir_futebol_presidio.lua` e `construir_mansao.lua`: montam o campo, o presídio e a ampliação da mansão. `construir_itens.lua` cria os controles dos itens de fuga.
- Torre da mansão, nesta ordem, depois de `construir_mansao.lua`: `construir_torre.lua`, `construir_torre_moveis.lua`, `construir_esgoto_garagem.lua` e `construir_biblioteca.lua`.
- `src/ServerScriptService/Codigos.lua`: lista de códigos. Se o repositório for público, qualquer pessoa pode ler os códigos.
