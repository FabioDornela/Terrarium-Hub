# Terrarium Hub 1.2

Painel local de acompanhamento manual para Blox Fruits. O arquivo de execução continua sendo Farol.lua. Ele preserva os perfis da série 1 e reúne a interface e a lógica sem baixar módulos externos.

## Primeiro teste

1. Abra Segredos e marque Early Access. O contador muda para 1 de 40 em um perfil novo.
2. Toque no alfinete da linha e em Fixar. Minimize a janela. Use o botão flutuante para desmarcar a entrada e toque em TERRARIUM para voltar.
3. Se você tiver teclado, toque no alfinete e em Definir tecla. Esc cancela, o X ao lado apaga o vínculo. Uma tecla ocupada gera uma mensagem. Segurar a tecla executa uma vez. A entrada fica suspensa durante a digitação.
4. Abra Console e toque em Gerar relatório. Confira o resultado em Ver relatório. O X da janela principal encerra a sessão.

## Abas

- Início registra o nível base sem os bônus dos segredos. A estimativa usa até 2800 de base e cinco níveis por segredo marcado. A meta alterna entre 2800 e 3000.
- Objetivos mostra as listas manuais de Godhuman, CDK, Skull Guitar e Race V4.
- Segredos contém 40 entradas com instruções e filtro de pendências. O último item exige os 39 anteriores e nível base 2800.
- Materiais compartilha os saldos com Objetivos.
- Atalhos permite ajustar os botões flutuantes e localizar os vínculos ativos. Arraste o botão para mudar a posição.
- Console mostra métricas da sessão, histórico local e relatórios.
- Perfis permite criar, duplicar, renomear, selecionar e remover perfis.
- Ajustes oferece três temas, escala, idioma parcial, barra de métricas e intervalo de atualização. No modo estreito a lateral mostra apenas ícones.

A lupa pesquisa funções e campos em todas as abas. O painel depende dos dados preenchidos por você. Ele não lê o inventário do jogo, executa farm, automatiza Trials ou Dungeons nem sincroniza contas. As simulações antigas ficaram restritas aos testes de lógica.

## Armazenamento e relatórios

Com readfile e writefile disponíveis, as preferências ficam em Farol-v1.json. O arquivo Farol-v1.json.bak guarda a versão válida anterior. Sem gravação, os dados ficam na memória da sessão. A exportação substitui Farol-share.json e a importação exige um nome novo.

O relatório automático começa ligado e solicita a substituição da área de transferência a cada dez minutos, inclusive com o painel minimizado. Desative a opção em Console se preferir. A cópia usa setclipboard ou toclipboard quando disponível. O painel não lê a área de transferência. Sem essas funções, abra o último relatório para selecionar o texto. A troca de perfil reinicia a contagem e limpa o relatório em memória.

## Compilação e testes

Execute node build.cjs na raiz e depois lua checks.test.lua com Lua 5.3. O primeiro comando gera Farol.lua e checks.test.lua. Use somente Farol.lua para abrir o painel. Consulte VALIDACAO.md para conhecer a cobertura e os limites dos testes.
