-- General: 界孙鲁班 (tj222__jiesunluban) / Skill: 谮毁
-- adapted from tenyear/pkg/tenyear_ex/skills/zenhui.lua
local zenhui = fk.CreateSkill {
  name = "tj222__zenhui",
}

Fk:loadTranslationTable{
  ["tj222__zenhui"] = "谮毁",
  [":tj222__zenhui"] = "当你使用【杀】或普通锦囊牌指定一名角色为唯一目标时，你可以令另一名其他角色选择一项：①交给你一张装备牌，然后代替你成为此牌的使用者并令此牌无法响应；②也成为此牌的目标并令你获得一点护甲，然后此技能本回合失效。",

  ["#tj222__zenhui-choose"] = "谮毁：令一名角色选择：交给你一张装备牌并成为%arg的使用者；或成为此牌的额外目标",
  ["#tj222__zenhui-give"] = "谮毁：交给 %dest 一张装备牌以成为此牌使用者（此牌不可响应），否则你成为此牌额外目标",
}

zenhui:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zenhui.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      #data.tos == 1 and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not player:isProhibited(p, data.card) and not table.contains(data.tos, p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not player:isProhibited(p, data.card) and not table.contains(data.tos, p)
    end)
    local to = room:askToChoosePlayers(player, {
      skill_name = zenhui.name,
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj222__zenhui-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = {}
    if table.find(to:getCardIds("he"), function(id)
      return Fk:getCardById(id).type == Card.TypeEquip
    end) then
      card = room:askToCards(to, {
        skill_name = zenhui.name,
        include_equip = true,
        min_num = 1,
        max_num = 1,
        pattern = ".|.|.|.|.|equip",
        prompt = "#tj222__zenhui-give::"..player.id,
        cancelable = true,
      })
    end
    if #card > 0 then
      room:obtainCard(player, card, true, fk.ReasonGive, to, zenhui.name)
      data.from = to
      data.disresponsiveList = table.simpleClone(room.players)
    else
      data:addTarget(to)
      room:sendLog{
        type = "#AddTargetsBySkill",
        from = player.id,
        to = {to.id},
        arg = zenhui.name,
        arg2 = data.card:toLogString(),
      }
      room:changeShield(player, 1)
      room:invalidateSkill(player, zenhui.name, "-turn")
    end
  end,
})

local function zenhuiUse(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  return e and e.data
end

-- (simulating useCard with the card that is being used breaks the engine, so judge by its intended target:
-- aimed at an enemy = harmful, at me/a friend = helpful)
-- AI (user): harmful card -> add an enemy (one with no equip must take the hit; else lowest hp);
-- helpful card -> add the friend with the fewest cards.
zenhui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local use = zenhuiUse(ai)
    if not use or #use.tos ~= 1 then return {}, 0 end
    local harmful = ai:isEnemy(use.tos[1])
    local pick, best
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v
      if harmful and ai:isEnemy(p) then
        v = 10 - p.hp + (table.find(p:getCardIds("he"), function(id)
          return Fk:getCardById(id).type == Card.TypeEquip end) and 0 or 5)
      elseif not harmful and ai:isFriend(p) then
        v = 10 - p:getHandcardNum()
      end
      if v and (not best or v > best) then pick, best = p, v end
    end
    return pick and { pick } or {}, 1
  end,
})
-- AI (the chosen player): hand over the cheapest equip rather than become a target of an enemy's
-- damaging/stealing card.
zenhui:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local use = zenhuiUse(ai)
    if not use or not ai:isEnemy(use.from) then return {}, 0 end
    local c = use.card
    if not (c.is_damage_card or table.contains({ "dismantlement", "snatch" }, c.trueName)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return zenhui
