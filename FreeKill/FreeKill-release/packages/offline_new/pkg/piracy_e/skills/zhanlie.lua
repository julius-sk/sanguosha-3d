
local zhanlie = fk.CreateSkill {
  name = "ofl_shi__zhanlie",
}

Fk:loadTranslationTable{
  ["ofl_shi__zhanlie"] = "战烈",
  [":ofl_shi__zhanlie"] = "当你使用牌时，你可以弃置任意张牌并选择前等量项：1.目标+1；2.伤害+1；3.不计次数；4.不能被响应。",

  ["#ofl_shi__zhanlie-invoke"] = "战烈：你可以弃置任意张牌，为此%arg执行前等量项：<br>目标+1；伤害+1；不计次数；不能被响应",
  ["#ofl_shi__zhanlie-choose"] = "战烈：为此%arg增加一个目标",

  ["$ofl_shi__zhanlie1"] = "且看此箭之下，焉有偷生之人？",
  ["$ofl_shi__zhanlie2"] = "哼，汝还能战否？",
  ["$ofl_shi__zhanlie3"] = "君头已在此，还不授首来降！",
}

zhanlie:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhanlie.name) and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 4,
      include_equip = true,
      skill_name = zhanlie.name,
      prompt = "#ofl_shi__zhanlie-invoke:::"..data.card:toLogString(),
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:throwCard(cards, zhanlie.name, player, player)
    if not player.dead and #data:getExtraTargets() > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = data:getExtraTargets(),
        min_num = 1,
        max_num = 1,
        prompt = "#ofl_shi__zhanlie-choose:::" .. data.card:toLogString(),
        skill_name = zhanlie.name,
        cancelable = false,
      })[1]
      data:addTarget(to)
    end
    if #cards >= 2 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if #cards >= 3 then
      if not data.extraUse then
        player:addCardUseHistory(data.card.trueName, -1)
        data.extraUse = true
      end
    end
    if #cards >= 4 then
      data:setDisresponsive()
    end
  end,
})

return zhanlie
