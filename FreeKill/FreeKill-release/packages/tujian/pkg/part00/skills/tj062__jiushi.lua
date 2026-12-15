-- General: 曹髦 (tj062__caomao)
-- Skill: 酒诗 (tj062__jiushi)
-- adapted from mobile/pkg/mobile_lxxh/skills/jiushi.lua (GPL-3.0)
local jiushi = fk.CreateSkill {
  name = "tj062__jiushi",
  tags = { Skill.Permanent },
}

Fk:loadTranslationTable{
  ["tj062__jiushi"] = "酒诗",
  [":tj062__jiushi"] = "持恒技，当你需要使用【酒】时，若你的武将牌正面朝上，你可以翻面，视为使用一张【酒】；当你受到伤害后，若你的武将牌背面朝上且未因受到此伤害而发动过“酒诗”，你可以翻面；当你翻面时，你随机获得牌堆中的一张锦囊牌。",

  ["#tj062__jiushi"] = "酒诗：你可以翻面，视为使用一张【酒】",
  ["#tj062__jiushi-turnover"] = "酒诗：是否翻回正面？",
}

jiushi:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj062__jiushi",
  pattern = "analeptic",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  before_use = function(self, player)
    player:turnOver()
  end,
  view_as = function(self, player, cards)
    local c = Fk:cloneCard("analeptic")
    c.skillName = jiushi.name
    return c
  end,
  enabled_at_play = function (self, player)
    return player.faceup
  end,
  enabled_at_response = function (self, player, response)
    return not response and player.faceup
  end,
})

jiushi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jiushi.name) and not player.faceup then
      local logic = player.room.logic
      local damage_event = logic:getCurrentEvent():findParent(GameEvent.Damage, true)
      return damage_event ~= nil and #logic:getEventsByRule(GameEvent.SkillEffect, 1, function(e)
        if e.data.skill.trueName == "jiushi" then
          local dying_event = e.parent
          if dying_event and dying_event.event == GameEvent.Dying then
            return dying_event.data.damage == data
          end
        end
      end, damage_event.id) == 0
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiushi.name,
      prompt = "#tj062__jiushi-turnover",
    })
  end,
  on_use = function (self, event, target, player, data)
    player:turnOver()
  end,
})

jiushi:addEffect(fk.TurnedOver, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiushi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = player.room:getCardsFromPileByRule(".|.|.|.|.|trick")
    if #cards > 0 then
      room:obtainCard(player, cards, false, fk.ReasonJustMove, player, jiushi.name)
    end
  end,
})

-- AI：受伤后背面朝上时翻回正面（还能拿一张锦囊），总是发动。
-- 视为【酒】只在濒死自救等响应时由引擎默认方案使用（出牌阶段翻面代价太大，不主动用）
jiushi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return jiushi
