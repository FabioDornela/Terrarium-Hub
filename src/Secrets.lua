-- Source and review date apply to every entry. Order matters for the final portal.
local secrets = {
    {island="Middle Town",name="Early Access",guide="Janus disponível. Pegue a chave perto do Aura Editor, abra a porta e retorne."},
    {island="Middle Town",name="Look out Duty",guide="Capitão disponível. Memorize as cores das velas por quatro rodadas."},
    {island="Middle Town",name="X Marks the Spot",guide="Junte o mapa, escave o tesouro e derrote os esqueletos."},
    {island="Jungle",name="Zipline Repair",guide="Prenda o gancho na plataforma e mire na margem oposta."},
    {island="Jungle",name="The Thieving Monkey",guide="Quando surgirem pegadas, siga a trilha do macaco."},
    {island="Jungle",name="Awakened Gorilla King",guide="Evento das bananas. Procure a bananeira grande e enfrente o chefe."},
    {island="Pirate Village",name="Free the Windmill",guide="Com Air Jump, solte as cinco cordas do moinho."},
    {island="Pirate Village",name="Tavern Brawl",guide="Quando começar a briga, derrote os três piratas na taverna."},
    {island="Pirate Village",name="Awakened Chef",guide="Evento do chef. Abasteça o caldeirão no andar superior e vença o chefe."},
    {island="Desert",name="Save Hasan",guide="Entre com areia escura, fale com Hasan e derrote quatro esqueletos. Volte a Hasan."},
    {island="Desert",name="Clean the Runes",guide="Limpe os oito monólitos com ataques básicos."},
    {island="Desert",name="Prickly Harvest",guide="Aceite a tarefa do mercador e colete dez pétalas nos cactos."},
    {island="Frozen Village",name="Breaking the Ice",guide="Quebre o gelo na caverna."},
    {island="Frozen Village",name="Build A Snowman",guide="Durante a nevasca, role e junte três bolas de neve."},
    {island="Frozen Village",name="Awakened Yeti",guide="Evento de energia escura. Destrua três blocos verdes e vença o Yeti."},
    {island="Marine Fortress",name="Raise the Flag",guide="Com Air Jump, entregue a corda a Parlus e complete o desafio."},
    {island="Marine Fortress",name="Pirate Raid",guide="Após o alerta, defenda o forte da frota."},
    {island="Marine Fortress",name="Awakened Vice Admiral",guide="Sob fogo dos canhões, destrua o topo do edifício central e vença o chefe."},
    {island="Lower Skylands",name="Missing Lightning Bolt",guide="Fale com o cientista e devolva o raio coletado no alto."},
    {island="Lower Skylands",name="Return the Treasure",guide="Durante a invasão, entre no castelo e recupere o tesouro."},
    {island="Lower Skylands",name="Unexpected Guest",guide="Acerte a nuvem amarela três vezes. Vença os inimigos e abra o baú."},
    {island="Prison",name="Prison Break",guide="Fale com os três fugitivos e derrote cada um."},
    {island="Prison",name="Mysterious Key",guide="Pegue a chave na varanda e abra o portão superior."},
    {island="Prison",name="Awakened Warden",guide="No evento da cela, acione as alavancas e vença o chefe."},
    {island="Colosseum",name="Gladiatorial Combat",guide="Peça o desafio ao imperador e complete três ondas."},
    {island="Colosseum",name="Previous Champions",guide="Comece no NPC de missões e ative quatro estátuas com as armas correspondentes."},
    {island="Colosseum",name="Crowded Colosseum",guide="Com arquibancadas cheias, atire em vinte alvos em noventa segundos."},
    {island="Magma Village",name="Magma Nest",guide="Ataque o gêiser no centro do lago de lava."},
    {island="Magma Village",name="Magma Ore Extraction",guide="Ao ouvir a perfuração, desça à mina, evite luzes e destrua a broca."},
    {island="Magma Village",name="Awakened Magma General",guide="Durante o tremor, quebre cinco gêiseres e vença o chefe."},
    {island="Underwater City",name="Ride the Bubble",guide="Entre na bolha branca ascendente."},
    {island="Underwater City",name="Scattered Light",guide="Desvie a luz pelos cristais até atingir a areia escura."},
    {island="Underwater City",name="Awakened Fishman Lord",guide="No evento, procure a pérola negra nas conchas e enfrente o chefe."},
    {island="Upper Skylands",name="The Old Temple",guide="Aceite a missão do segundo NPC, feche o circuito e devolva a relíquia."},
    {island="Upper Skylands",name="Awakened Sky Warlord",guide="Durante a tempestade, ataque as nuvens escuras e vença o chefe."},
    {island="Upper Skylands",name="Awakened Lightning God",guide="Quando o sino brilhar, siga os símbolos das armas e enfrente o chefe."},
    {island="Fountain City",name="Pipe Repairs",guide="Realinhe os canos da fonte com golpes básicos."},
    {island="Fountain City",name="Sewer Gang",guide="Abra o bueiro e limpe três salas até derrotar o chefe."},
    {island="Fountain City",name="Awakened Cyborg",guide="Durante o evento magnético, repare a fiação e enfrente o chefe."},
    {island="Middle Town",name="Portal final • relato da comunidade",guide="Após 39 segredos e nível 2995, selecione sem viajar os dois inícios, pirata e marinha, depois de Jungle até Fountain na ordem da lista. Confirme no jogo."},
}
for i,v in ipairs(secrets) do
    v.source = i==40 and "https://www.reddit.com/r/bloxfruits/comments/1wne5ni/" or "https://www.gamersberg.com/blox-fruits/wiki/puzzles/island-secrets"
    v.reviewed="2026-12-27"
    v.reward=5
end
return secrets
