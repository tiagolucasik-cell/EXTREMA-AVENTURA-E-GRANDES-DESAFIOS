# Extrema Aventura e Grandes Desafios

Jogo de Roblox com nove modos, todos acessados por portais no lobby:

- **Arena**: ondas de zumbis, com chefes a cada 5 ondas (SEU 67 e ROBÔ 42).
- **Corrida**: kart contra o relógio, 3 voltas, turbos e moedas na pista.
- **Vila dos Lanchinhos**: compre lanchinhos na esteira, ganhe moedas por segundo, roube dos vizinhos e evolua a casa até o nível 100.
- **Mansão do 67**: mansão de 2 andares com 12 monstros, 3 corações e três jeitos de fugir.
- **Labirinto do Medo**: labirinto sorteado a cada rodada, 8 bichos, armadilhas de susto e 3 vidas.
- **Naves de Combate**: até 4 naves numa arena no espaço; robôs ocupam as vagas livres.
- **Futebol**: 3 contra 3, até 5 pessoas; robôs completam os times.
- **Obby Radical**: portal direto para as 5 etapas do obby do presídio, sem o labirinto.
- **Fuga do Presídio**: o modo mais difícil: labirinto com 10 guardas, alarmes a laser e 5 cartões, obby em 4 etapas e sala dos robôs a laser.

O lobby também tem a Loja Sombria (personagens de terror), a roleta grátis, a roleta premium e os códigos de presente. Eventos acontecem sozinhos a cada 4 minutos.

## Arquivos

- `extrema-aventura.rbxl`: o jogo completo (mapa e scripts). Abra no Roblox Studio.
- `src/`: cópia dos scripts em texto, para ler e comparar versões. O jogo usa os scripts que estão dentro do `.rbxl`.
- `src/ferramentas/construir_novidades.lua`: monta no mapa os portais novos, a Loja Sombria, as roletas, a arena das naves e o labirinto.
- `src/ferramentas/construir_futebol_presidio.lua` e `construir_mansao.lua`: montam o campo, o presídio e a ampliação da mansão. `construir_itens.lua` cria os controles dos itens de fuga.
- `src/ServerScriptService/Codigos.lua`: lista de códigos. Se o repositório for público, qualquer pessoa pode ler os códigos.
