# Terrarium-Hub

## Farol 1.1 • planejador local
27/12/2026

Farol.lua reúne a interface e a lógica em um único arquivo Lua compatível com a sintaxe de Luau. O projeto começou do zero porque o anexo continha o pedido em texto e a pasta não tinha um script anterior.

## Relatório de desenvolvimento

Abra Farol.lua por inteiro no editor com o jogo carregado. O pacote é independente e não precisa de loadstring, URL pública ou sessão GitHub dentro do script.

Em Console, a cópia automática começa ligada e substitui o texto da área de transferência a cada 600 segundos de execução. Os segundos restantes aparecem no rodapé. Minimizar preserva o relógio. Fechar ou trocar de perfil encerra a contagem daquele perfil. Reativar inicia um intervalo completo. Após uma suspensão longa, sai no máximo um relatório por vez. O relatório manual não reinicia a contagem.

Use Copiar relatório agora para testar e cole em um campo de texto para conferir. Se não houver permissão, abra Ver último relatório e toque em Selecionar tudo para copiar pelo sistema. O relatório fica em memória até o próximo, a troca de perfil ou o encerramento. O arquivo de preferências não contém o relatório. A pausa é salva por perfil quando existe acesso ao disco.

A interface indica que solicitou a cópia. Ela não lê o clipboard para confirmar. O relatório reúne médias, mínimos e máximos da sessão, contadores, ambiente, tela, progresso informado, objetivos, pendências, agentes simulados, atalhos e até 40 eventos técnicos. Não inclui nomes de jogadores, texto de campos livres, nomes de perfis ou mensagens de erro brutas. O contador registra falhas capturadas nos comandos, na geração e na cópia. Não coleta o log global do cliente e não envia dados pela rede.

## Uso

Em uma sessão cliente com as APIs do Roblox, abra Farol.lua como script local. A janela é criada em PlayerGui. Compatibilidade experimental com Arceus X, Ayres-X do MkCheats e Delta. Não há downloads em execução. O código não controla contas nem envia comandos ao jogo.

1. Em Progresso, informe o nível convencional de 0 a 2800. Se já conhece seus níveis secretos, desconte-os do nível total antes de preencher a base. Confirme os campos saindo da caixa de texto.
2. Marque no Island Secrets apenas as missões já concluídas. O nível mostrado é uma estimativa do teto com cinco níveis por segredo. Não serve de comprovante de recebimento. A etapa 40 requer base 2800 e as 39 anteriores. Procure o nome da ilha na barra superior.
3. Em Estilos, CDK, Skull Guitar e Race V4, preencha os valores e marque as etapas cumpridas. O painel de inventário usa os mesmos valores. Uma confirmação final prevalece sobre requisitos históricos, como materiais já consumidos.
4. Em Kaitun, selecione a meta e inicie uma cópia simulada. Cada ciclo avança cem níveis convencionais, marca uma missão ou preenche uma condição. Não estima tempo ou custos reais. A cópia não altera o registro. Descarte-a para reler o perfil.
5. Em Grupo, selecione a prioridade, ajuste raças e inicie uma Trial V4. Para Sea Dungeons, inicie pela aba correspondente. Os três agentes são locais e fictícios. Troque o servidor de um deles, atrase ou desconecte para conferir a pausa. Corrija o impedimento para retomar. O treino é contado só para o participante prioritário. A escolha de saída antes do chefe fica em Sea Dungeons.
6. Em cada comando, toque no botão com traço ou nome da tecla, depois pressione uma tecla física. Escape cancela. O × ao lado remove a tecla. O + cria um botão flutuante arrastável. Toque no círculo para desafixar. Em Atalhos ajuste tamanho e opacidade. Os campos de dados e navegação não são comandos vinculáveis.
7. O botão − minimiza. FAROL traz a janela de volta. O × superior encerra. Reabrir desmonta a janela anterior.
8. Em Ajustes, digite um novo nome antes de criar, duplicar, renomear ou importar. Para excluir escreva EXCLUIR no nome. Para restaurar o perfil escreva RESET. Não use dados confidenciais. A opção de inglês traduz a navegação e parte dos comandos. Os guias permanecem em português.
9. Em Desempenho os intervalos lógicos são 2 s, 1 s e 0,65 s. FPS estima a frequência de Heartbeat. Memória mede o heap Lua disponível, não apenas o Farol. Ping depende da API do cliente.

## Arquivos locais

Quando readfile e writefile estão disponíveis, o menu grava Farol-v1.json e mantém a revisão válida anterior em Farol-v1.json.bak. Recuperação na ordem arquivo principal, backup e padrões. Sem acesso ao disco aparece RAM e os dados duram a sessão. Exportar grava Farol-share.json e substitui uma exportação anterior. Importar cria um perfil. Não existe serviço externo de sincronização.

## Construção e testes

A partir da raiz do projeto, execute node build.cjs para gerar Farol.lua e checks.test.lua. Com um interpretador Lua 5.3, execute lua checks.test.lua. Não execute a suíte como menu. Nenhum pacote npm é necessário. O teste da GUI usa objetos simulados.

- src/Core.lua concentra configurações, validação, atalhos e dimensões.
- src/Secrets.lua contém a ordem das ilhas, instruções e fontes.
- src/Planner.lua contém objetivos e a progressão simulada.
- src/Group.lua coordena três agentes com barreira de prontidão.
- src/App.lua constrói a interface e integra entrada, gravação e relógio.
- tests reúne a lógica, o ambiente simulado e testes de navegação.

- src/Report.lua agenda, compõe e solicita a cópia dos diagnósticos.

## Histórico

1.1. Adicionados relatórios locais, recuperação de cópia manual, espera pelo jogador e verificação das funções disponíveis em tempo de execução.

Versão inicial. Quinze abas, atalhos, painéis, três temas, perfis, dois objetivos de nível, catálogo de segredos e simulações locais.

