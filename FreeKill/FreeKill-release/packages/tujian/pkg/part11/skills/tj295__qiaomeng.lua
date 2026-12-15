-- General: 军公孙瓒 (tj295__jungongsunzan) / Skill: 趫猛 (tj295__qiaomeng)  -- original
local S = require "packages.tujian.pkg.summon_util"

local qiaomeng = fk.CreateSkill {
  name = "tj295__qiaomeng",
}

Fk:loadTranslationTable{
  ["tj295__qiaomeng"] = "趫猛",
  [":tj295__qiaomeng"] = "每轮开始时，你声明一种颜色，当你使用该颜色的基本牌或锦囊牌指定其他角色为目标后，你可以弃置其中一名目标角色一张牌，若弃置的牌为：锦囊牌，此牌不能被响应；装备牌，你获得之。每当你发动“趫猛”时，你可以将每个“白马义从”单位座次移动1。",
  ["#tj295__qiaomeng-color"] = "趫猛：声明一种颜色",
  ["#tj295__qiaomeng-choose"] = "趫猛：你可以弃置一名目标角色的一张牌",
  ["@tj295__qiaomeng-round"] = "趫猛",
}

qiaomeng:addEffect(fk.RoundStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qiaomeng.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "red", "black" },
      skill_name = qiaomeng.name,
      prompt = "#tj295__qiaomeng-color",
    })
    room:setPlayerMark(player, "@tj295__qiaomeng-round", choice)
  end,
})

local function targets(player, data)
  return table.filter(data.use.tos, function(p)
    return p ~= player and not p.dead and not p:isNude()
  end)
end

qiaomeng:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaomeng.name) and data.firstTarget and
      (data.card.type == Card.TypeBasic or data.card.type == Card.TypeTrick) and
      data.card:getColorString() == player:getMark("@tj295__qiaomeng-round") and #targets(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = targets(player, data),
      min_num = 1,
      max_num = 1,
      prompt = "#tj295__qiaomeng-choose",
      skill_name = qiaomeng.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = room:askToChooseCard(player, { target = to, flag = "he", skill_name = qiaomeng.name })
    local card = Fk:getCardById(id)
    room:throwCard(id, qiaomeng.name, to, player)
    if card.type == Card.TypeTrick then
      data.use.disresponsiveList = table.simpleClone(room.players)
    elseif card.type == Card.TypeEquip and not player.dead and room:getCardArea(id) == Card.DiscardPile then
      room:obtainCard(player, id, true, fk.ReasonJustMove, player, qiaomeng.name)
    end
    for _, unit in ipairs(S.unitsOf(player)) do
      if player.dead then break end
      if unit.general:startsWith("tj295__baima") then
        S.askShift(player, unit, qiaomeng.name)
      end
    end
  end,
})

-- AI：声明手里基本牌 + 锦囊牌更多的颜色；指定目标后弃一名敌方目标的牌（手牌+装备最多的）。
-- 白马义从的座次移动（tj_summon_shift_*）留给以后的召唤位置 AI，暂时一律不动。
qiaomeng:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "red") then
      local n = { red = 0, black = 0 }
      for _, id in ipairs(ai.player:getCardIds("h")) do
        local c = Fk:getCardById(id)
        if (c.type == Card.TypeBasic or c.type == Card.TypeTrick) and n[c:getColorString()] then
          n[c:getColorString()] = n[c:getColorString()] + 1
        end
      end
      return { n.black > n.red and "black" or "red" }, 1
    end
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    return { choices[1] }, 0
  end,
})

qiaomeng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return qiaomeng
