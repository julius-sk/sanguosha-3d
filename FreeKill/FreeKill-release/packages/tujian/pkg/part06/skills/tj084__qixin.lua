-- General: tj084__liujinliupei (刘衿&刘佩)  Skill: tj084__qixin (契心)
-- adapted from tenyear/tenyear_huicui/skills/qixin.lua
local qixin = fk.CreateSkill{
  name = "tj084__qixin",
}

Fk:loadTranslationTable{
  ["tj084__qixin"] = "契心",
  [":tj084__qixin"] = "每回合限两次，当你不因此技能而使用一张基本牌/一次性摸两张牌时，你可以摸两张牌/使用一张基本牌，你以此法获得或使用的牌无距离次数限制。",

  ["#tj084__qixin-draw"] = "契心：你可以摸两张牌（这些牌无距离次数限制）",
  ["#tj084__qixin-use"] = "契心：你可以使用一张基本牌（无距离次数限制）",
  ["@@tj084__qixin-inhand"] = "契心",
}

qixin:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qixin.name) and player:usedSkillTimes(qixin.name, Player.HistoryTurn) < 2 then
      for _, move in ipairs(data) do
        if move.to == player and move.moveReason == fk.ReasonDraw and move.skillName ~= qixin.name and
          #move.moveInfo == 2 then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseCard(player, {
      skill_name = qixin.name,
      pattern = ".|.|.|.|.|basic",
      prompt = "#tj084__qixin-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        bypass_distances = true,
        extraUse = true,
        not_passive = true,
      },
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local use = event:getCostData(self).extra_data
    use.extraUse = true
    use.extra_data = use.extra_data or {}
    use.extra_data.tj084__qixin_card = true
    player.room:useCard(use)
  end,
})

qixin:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qixin.name) and
      data.card.type == Card.TypeBasic and not (data.extra_data or {}).tj084__qixin_card and
      player:usedSkillTimes(qixin.name, Player.HistoryTurn) < 2
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qixin.name,
      prompt = "#tj084__qixin-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, qixin.name, "top", "@@tj084__qixin-inhand")
  end,
})

-- cards obtained by this skill have no distance/times limit
qixin:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@tj084__qixin-inhand") > 0
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and card:getMark("@@tj084__qixin-inhand") > 0
  end,
})

qixin:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not data.card:isVirtual() and data.card:getMark("@@tj084__qixin-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- AI: the draw half is free; the "use a basic card" half is a plain askToUseCard that the engine's card AI answers
qixin:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return qixin
