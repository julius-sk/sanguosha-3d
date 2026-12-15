-- General: 谋陈群 (tj032__mouchenqun) / Skill: 品第（你的部分；其他角色的部分是 tj032__pindi&）
-- original
-- 判断（待用户确认）：你的部分「令一名角色」可以选自己；X 至少为 1；对没有品阶的角色无效（不能选）。
local P = require "packages.tujian.pkg.part12.pinjie_util"

local pindi = fk.CreateSkill {
  name = "tj032__pindi",
  attached_skill_name = "tj032__pindi&",
}

Fk:loadTranslationTable{
  ["tj032__pindi"] = "品第",
  [":tj032__pindi"] = "每名其他角色出牌阶段限一次，其可以交给你X张手牌然后令品阶-2X。你的出牌阶段限一次，你可以弃置X张牌然后令一名角色品阶+2X。",

  ["#tj032__pindi"] = "品第：弃置X张牌，令一名角色品阶数+2X（品阶降低）",
}

pindi:addEffect("active", {
  anim_type = "control",
  prompt = "#tj032__pindi",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and P.has(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local x = #effect.cards
    room:throwCard(effect.cards, pindi.name, player, player)
    if not to.dead then
      P.change(to, 2 * x)
    end
  end,
})

-- AI：手牌至少 3 张时，弃一张最不值钱的牌把品阶最小（≤6）的敌人品阶 +2
local U12 = require "packages.tujian.pkg.part12.p12_util"
pindi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    if player:getHandcardNum() < 3 then return end
    local tos = table.filter(player.room.alive_players, function(p)
      return ai:isEnemy(p) and P.has(p) and P.get(p) <= 6
    end)
    if #tos == 0 then return end
    table.sort(tos, function(a, b) return P.get(a) < P.get(b) end)
    local cards = table.filter(player:getCardIds("h"), function(id)
      return not player:prohibitDiscard(id) and Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return end
    return { U12.aiCheapest(ai, cards, 1), { tos[1] } }, 20
  end,
})

return pindi
