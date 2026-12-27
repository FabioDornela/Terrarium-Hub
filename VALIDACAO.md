# Terrarium Hub 1.2

Em 27 de dezembro de 2026, a compilação com Node e a suíte local em Fengari passaram em 224 verificações. Repetimos 62 verificações da interface com o arquivo de execução montado, separado dos módulos de simulação. Essas 62 verificações têm cobertura em comum com as 224.

## Escopo

- Atalhos, conflito de tecla, tecla segurada, cancelamento, remoção, foco e sincronização entre clique e teclado.
- Navegação nas oito abas, busca, alternância de tema, mudança de dimensões e acesso por botão flutuante.
- Nível base, segredos, saldo compartilhado entre páginas, listas manuais e perfis.
- Gravação e recuperação por cópia de segurança com armazenamento e serialização simulados.
- Relógio de dez minutos, pausa, janela minimizada, cópia manual, falha de cópia e desconexão de eventos.
- Testes isolados de planejamento e coordenação local herdados da versão anterior. O pacote Farol.lua exclui essas simulações.

## Limites

As prévias de layout usaram as posições e dimensões geradas pela interface em um ambiente simulado de 800 por 400, 380 por 720 e 1024 por 640. A fonte, o toque, o recorte e as métricas podem variar no cliente. Os testes simulam serviços do Roblox e funções de executor. Não houve execução no Roblox, Delta, Arceus X ou Ayres e não houve validação dos requisitos do jogo ao vivo.
