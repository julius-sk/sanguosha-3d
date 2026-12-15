
local tianjiao = fk.CreateSkill{
  name = "tianjiao",
}

Fk:loadTranslationTable{
  ["tianjiao"] = "天骄",
  [":tianjiao"] = "你对手牌不小于你的角色使用牌无距离次数限制；牌堆洗牌或其他技能发动后，你可以将至少一张牌当任意基本牌使用。",

  ["#tianjiao-use"] = "天骄：你可以将至少一张牌当任意基本牌使用",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames("b"),
      skill_name = tianjiao.name,
      prompt = "#tianjiao-use",
      cancelable = true,
      extra_data = {
        extraUse = false,
      },
      card_filter = {
        n = { 1, 999 },
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
}

tianjiao:addEffect(fk.AfterDrawPileShuffle, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tianjiao.name) and
      (not player:isNude() or #player:getHandlyIds() > 0) and
      player:usedSkillTimes(tianjiao.name, Player.HistoryTurn) < 20
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tianjiao:addEffect(fk.AfterSkillEffect, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianjiao.name) and
      data.skill:isPlayerSkill(player) and data.skill:getSkeleton().name ~= tianjiao.name and not data.skill.is_delay_effect and
      (not player:isNude() or #player:getHandlyIds() > 0) and
      player:usedSkillTimes(tianjiao.name, Player.HistoryTurn) < 20
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tianjiao:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:hasSkill(tianjiao.name) and card and to and to:getHandcardNum() >= player:getHandcardNum()
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return player:hasSkill(tianjiao.name) and card and to and to:getHandcardNum() >= player:getHandcardNum()
  end,
})

return tianjiao
