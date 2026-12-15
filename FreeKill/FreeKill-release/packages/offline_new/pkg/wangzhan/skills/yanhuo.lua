
local yanhuo = fk.CreateSkill {
  name = "wzzz__yanhuo",
}

Fk:loadTranslationTable{
  ["wzzz__yanhuo"] = "延祸",
  [":wzzz__yanhuo"] = "当你死亡时，你可以选择一项：1.令本局游戏【杀】造成的伤害+1；2.令伤害来源弃置X张牌（X为你的牌数）。",

  ["#wzzz__yanhuo-invoke"] = "延祸：你可以选择一项",
  ["wzzz__yanhuo_damage"] = "本局游戏【杀】伤害+1",
  ["wzzz__yanhuo_discard"] = "%dest弃置%arg张牌",
  ["@@wzzz__yanhuo"] = "延祸无穷",

  ["$wzzz__yanhuo1"] = "你们，都要为我殉葬！",
  ["$wzzz__yanhuo2"] = "杀了我，你们也别想活！",
}

yanhuo:addEffect(fk.Death, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yanhuo.name, false, true)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "wzzz__yanhuo_damage" }
    if data.damage and data.damage.from and data.damage.from ~= player and not player:isNude() and not data.damage.from:isNude() then
      table.insert(choices, "wzzz__yanhuo_discard::"..data.damage.from.id..":"..#player:getCardIds("he"))
    end
    local choice = room:askToChoice(player, {
      skill_name = yanhuo.name,
      prompt = "#wzzz__yanhuo-invoke",
      choices = choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      if choice == "wzzz__yanhuo_damage" then
        event:setCostData(self, { choice = choice })
      else
        event:setCostData(self, { tos = { data.damage.from }, choice = choice })
      end
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "wzzz__yanhuo_damage" then
      local banner = room:getBanner("@@wzzz__yanhuo") or 0
      banner = banner + 1
      room:setBanner("@@wzzz__yanhuo", banner)
    else
      room:askToDiscard(data.damage.from, {
        min_num = #player:getCardIds("he"),
        max_num = #player:getCardIds("he"),
        include_equip = true,
        skill_name = yanhuo.name,
        cancelable = false,
      })
    end
  end,
})

yanhuo:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.room:getBanner("@@wzzz__yanhuo") and data.card.trueName == "slash"
  end,
  on_refresh = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player.room:getBanner("@@wzzz__yanhuo")
  end,
})

return yanhuo
