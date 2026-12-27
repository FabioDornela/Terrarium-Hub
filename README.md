# Terrarium Hub 1.3 dev

In Farm, choose Melee or Sword and turn on Auto Farm Level near a quest giver or during an English defeat quest. Select the target yourself if a dialog appears. Only matching standard proximity prompts are supported. Nearby loaded quest givers and the visible objective determine the target. Direct walking may stop at obstacles. Tool activation does not prove damage. Check Console for diagnostics. Auto report requests clipboard replacement every ten minutes while enabled.

The controller checks the objective and XP or level before continuing. It does not travel between islands. Player Profile is a separate manual tracker. Island Secrets, Kaitun, gear acquisition, V4 and Dungeons are not automated. Settings use Terrarium-dev13.json with a fallback read of Farol-v1.json.

Run node build.cjs and lua checks.test.lua. Only Farol.lua is the client.
