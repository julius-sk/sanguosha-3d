-- General: 军曹纯 (tj044__juncaochun) / Skill: 缮甲 (tj044__shanjia)  -- original
local S = require "packages.tujian.pkg.summon_util"

local shanjia = fk.CreateSkill {
  name = "tj044__shanjia",
}

Fk:loadTranslationTable{
  ["tj044__shanjia"] = "缮甲",
  [":tj044__shanjia"] = "出牌阶段，你可将任意张牌当一张不计次数和距离的【杀】使用（至少为1，至多为5，且本回合不可重复）。若你以此法对唯一目标造成了伤害，你从牌堆或弃牌堆随机获得一张装备牌并摸X张牌，然后你本回合不能再对目标角色发动此技能（X为本回合你使用牌指定其为目标的次数与此技能发动次数之和）。你杀死一名角色后发动“突骑”的召唤效果。",
  ["#tj044__shanjia"] = "缮甲：将1~5张牌当不计次数和距离的【杀】使用（张数本回合不可重复）",
}

shanjia:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#tj044__shanjia",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected < 5
  end,
  view_as = function(self, player, cards)
    if #cards < 1 or #cards > 5 or table.contains(player:getTableMark("tj044__shanjia_nums-turn"), #cards) then return end
    local card = Fk:cloneCard("slash")
    card.skillName = shanjia.name
    card:addSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    player.room:addTableMark(player, "tj044__shanjia_nums-turn", #use.card.subcards)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return #player:getTableMark("tj044__shanjia_nums-turn") < 5
  end,
  enabled_at_response = Util.FalseFunc,
})

shanjia:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, shanjia.name)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and table.contains(card.skillNames, shanjia.name)
  end,
})

shanjia:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and card and table.contains(card.skillNames, shanjia.name) and
      table.contains(from:getTableMark("tj044__shanjia_ban-turn"), to.id)
  end,
})

-- 记录本回合你使用牌指定各角色为目标的次数
shanjia:addEffect(fk.TargetSpecified, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(shanjia.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(data.to, "tj044__shanjia_aim" .. player.id .. "-turn", 1)
  end,
})

shanjia:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shanjia.name) and
      table.contains(data.card.skillNames, shanjia.name) and #data.tos == 1 and data.damageDealt and
      data.damageDealt[data.tos[1]]
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.tos[1]
    local ids = room:getCardsFromPileByRule(".|.|.|.|.|equip", 1, "allPiles")
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, shanjia.name)
    end
    if player.dead then return end
    local x = to:getMark("tj044__shanjia_aim" .. player.id .. "-turn") + #player:getTableMark("tj044__shanjia_nums-turn")
    player:drawCards(x, shanjia.name)
    room:addTableMark(player, "tj044__shanjia_ban-turn", to.id)
  end,
})

shanjia:addEffect(fk.Deathed, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shanjia.name) and data.killer == player and S.summoners["tj044__tuqi"] ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, "tj044__tuqi")
  end,
})

-- AI（出牌阶段）：用本回合还没用过的最小张数 n 的最不值钱的牌当【杀】（n ≤ 2；手牌 ≥ 6 时 n ≤ 3），
-- 对推演收益最高的目标使用。【桃】不拿来转化。
shanjia:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local used = player:getTableMark("tj044__shanjia_nums-turn")
    local n = 1
    while table.contains(used, n) do n = n + 1 end
    if n > (player:getHandcardNum() >= 6 and 3 or 2) then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(cards, "keep_value")
    if #cards < n then return nil end
    local pick, cost = {}, 0
    for i = 1, n do
      ai:selectCard(cards[i], true)
      table.insert(pick, cards[i])
      cost = cost + ai:getCardValue(cards[i], "keep_value") / 10
    end
    local best, best_val = nil, 0
    local card = ai:getSelectedCard()
    if card then
      for targets in self:searchTargetSelections(ai) do
        if #targets == 1 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = targets, card = card }
          end) - cost
          if v > best_val then best, best_val = { pick, targets }, v end
        end
      end
    end
    ai:unSelectAllTargets()
    for i = #pick, 1, -1 do ai:selectCard(pick[i], false) end
    return best, best_val
  end,
})

return shanjia
