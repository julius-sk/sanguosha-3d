-- General: tj353__zhugejing (诸葛京)  Skill: 研作
-- adapted from tenyear/pkg/tenyear_huicui/skills/yanzuo.lua (FreeKill community package, GPL-3.0)

local tj353__yanzuo = fk.CreateSkill {
  name = "tj353__yanzuo",
  derived_piles = "tj353__yanzuo",
}

Fk:loadTranslationTable{
  ["tj353__yanzuo"] = "研作",
  [":tj353__yanzuo"] = "出牌阶段限一次，你可以将一张牌置于武将牌上，然后视为使用一张你的武将牌上已有的基本牌或普通锦囊牌。",

  ["#tj353__yanzuo"] = "研作：将一张基本牌或普通锦囊牌置为“研作”牌，然后视为使用一张“研作”牌",
  ["#tj353__yanzuo-ask"] = "研作：视为使用一张牌",

}

tj353__yanzuo:addEffect("active", {
  anim_type = "special",
  prompt = "#tj353__yanzuo",
  card_num = 1,
  target_num = 0,
  times = function(self, player)
    return player.phase == Player.Play and (1 + player:getMark("tj353__zuyin") - player:usedSkillTimes(tj353__yanzuo.name, Player.HistoryPhase)) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj353__yanzuo.name, Player.HistoryPhase) < 1 + player:getMark("tj353__zuyin")
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:addToPile(tj353__yanzuo.name, effect.cards, true, tj353__yanzuo.name, player)
    if player.dead then return end
    local cards = table.filter(player:getPile(tj353__yanzuo.name), function(id)
      local card = Fk:getCardById(id)
      return card.type == Card.TypeBasic or card:isCommonTrick()
    end)
    if #cards > 0 then
      local use = room:askToUseRealCard(player, {
        pattern = cards,
        skill_name = tj353__yanzuo.name,
        prompt = "#tj353__yanzuo-ask",
        extra_data = {
          bypass_times = true,
          expand_pile = cards,
        },
        cancelable = false,
        skip = true,
      })
      if use then
        local card = Fk:cloneCard(use.card.name, use.card.suit, 0)
        card.skillName = tj353__yanzuo.name
        room:useCard{
          card = card,
          from = player,
          tos = use.tos,
          extraUse = true,
        }
      end
    end
  end,
})

tj353__yanzuo:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "tj353__zuyin", 0)
end)

-- AI：先把【杀】放上去（配合“祖荫”挡杀），否则放一张武将牌上还没有的基本/普通锦囊里最不值钱的，再不然放最不值钱的牌；
-- 只要放完后武将牌上有可视为使用的牌就发动。视为使用哪张交给引擎默认
tj353__yanzuo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local pile = ai.player:getPile(tj353__yanzuo.name)
    local names = {}
    for _, id in ipairs(pile) do names[Fk:getCardById(id).trueName] = true end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local function ok(id)
      local c = Fk:getCardById(id)
      return (c.type == Card.TypeBasic or c:isCommonTrick()) and not names[c.trueName]
    end
    local pick = (not names.slash and table.find(cards, function(id) return Fk:getCardById(id).trueName == "slash" end))
      or table.find(cards, ok) or cards[1]
    local usable = ok(pick) or table.find(pile, function(id)
      local c = Fk:getCardById(id)
      return c.type == Card.TypeBasic or c:isCommonTrick()
    end)
    if not usable then return nil end
    return { { pick }, {} }, 30
  end,
})

return tj353__yanzuo
