# Source attribution for 1.3

src/Farm.lua contains the three upstream MIT license notices. build.cjs includes them in Farol.lua. No upstream script is fetched at runtime.

| Project | Reviewed file and Git blob | Adaptation |
|---|---|---|
| [Corny](https://github.com/Urvoge/Corny/blob/main/games/BloxFruits.lua#L22259) | games/BloxFruits.lua, 47379fddbfc2a1965e28e54c064840e244841749 | nearestEnemy, local search radius and player exclusion |
| [UnknownHub](https://github.com/UnknownHQ/UnknownHub/blob/main/Games/BloxFruits.luau#L6721) | Games/BloxFruits.luau, 510dc5530364938988de8b71f202329781c49ba8 | autoEquipSelectedWeapon, melee matching and backpack selection |
| [Black Hub](https://github.com/samueldavi1520samuxx-lab/Black-hub-/blob/main/blackhub.lua#L167) | blackhub.lua, 4052bfdfdc0cdfaea1a2aa978d709b47f4d0cb41 | U:Attack and U:GetStat, standard tool activation and value lookup |

Only the listed portions were adapted. The review did not establish the safety of the complete upstream scripts. No leaked source was included.

## Historical notes for version 1.2

Earlier research

As licenças são as declaradas pelos repositórios na consulta, sem garantia sobre dependências de terceiros ou versões futuras. Não houve auditoria integral dos repositórios.

| Projeto | Licença | Observação |
|---|---|---|
| https://github.com/UnknownHQ/UnknownHub | MIT | HUD por toque e limpeza de sessão. Dependência remota. |
| https://github.com/Urvoge/Corny | MIT | Missões e métricas. Telemetria condicional. |
| https://github.com/samueldavi1520samuxx-lab/Black-hub- | MIT | Idioma e perfis. Arraste por mouse. |
| https://github.com/arda201415/Abysall | MIT | Ciclo de vida de eventos. Depende de carregador. |
| https://github.com/hoanggiabao2k11/Showaccbloxfruit | Apache-2.0 | Painel de inventário. Dados pontuais. |
| https://github.com/rafaelvieira123jr-hub/Eclipse-hub | MIT | Abas e toque. Nomes de arquivo inconsistentes. |
| https://github.com/stepankarlov701-lgtm/BLOX_FRUITS-HUB | Apache-2.0 | Estados e eventos. Atualização frequente. |
| https://github.com/hackersystemlinuxmint-cyber/Bloxfruit | Apache-2.0 | Console local. Arraste por mouse. |
| https://github.com/GigaMechanicRear/blox_fruits | MIT | Abas. Depende de Rayfield remoto. |
| https://github.com/iSymboldsc/iSyHub | Apache-2.0 | Configuração e busca. Exemplo limitado. |
| https://github.com/Footagesus/WindUI | MIT | Interface mobile modular. Recursos externos opcionais. |
| https://github.com/deividcomsono/Obsidian | MIT | Configurações e temas. Dependências remotas. |
| https://github.com/SiriusSoftwareLtd/Rayfield | Apache-2.0 | Menus mobile. Opções de telemetria. |
| https://github.com/dawid-scripts/Fluent | MIT | Notificações. Manutenção antiga. |

Banana Hub, Azure X, MoonDiety, Void Hub, RedZ, Hoho, Maru, W-Azure e Quantum Onyx não foram incorporados. Não há validação suficiente de autoria, autorização de reutilização e integridade do código de cada cadeia de carregamento. A avaliação individual aprofundada dos nove permanece pendente.

## Mecânicas

Consulta em 27/12/2026. As fontes são comunitárias e podem ficar desatualizadas.

- https://www.gamersberg.com/blox-fruits/wiki/puzzles/island-secrets
- https://www.reddit.com/r/bloxfruits/comments/1wne5ni/ (última etapa, nome descritivo)
- https://bloxfruitswiki.org/wiki/levels/secret-levels/
- https://obbyhop.com/blox-fruits/godhuman/
- https://blox-fruitswiki.com/wiki/yama/
- https://bloxfruitbrasil.com/blog/quanto-custa-cdk-blox-fruits
- https://www.gamersberg.com/blox-fruits/wiki/puzzles/skull-guitar-puzzle
- https://bloxfruitswiki.org/wiki/race-awakening/puzzle/
- https://bloxfruitswiki.org/wiki/sea-dungeon-entrance/
- https://bloxfruitswiki.org/wiki/sea-dungeons/
- https://www.gamersberg.com/blox-fruits/wiki/mechanics/dungeons

Level route hints, not live validation. https://bffr.fr/wiki/en/quetes/quests/ and https://bloxfruitswiki.org/wiki/submerged-island/
