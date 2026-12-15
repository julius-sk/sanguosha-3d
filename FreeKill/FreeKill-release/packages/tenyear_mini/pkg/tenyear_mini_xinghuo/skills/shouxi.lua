
local shouxi = fk.CreateSkill {
  name = "ty_m__shouxi",
}

Fk:loadTranslationTable{
  ["ty_m__shouxi"] = "守玺",
  [":ty_m__shouxi"] = "当你成为【杀】的目标后，你可以声明一种牌名（每种牌名限一次），"..
  "然后除非使用者置一张你声明的牌，否则此【杀】对你无效。",

  ["@$ty_m__shouxi"] = "守玺",
  ["#ty_m__shouxi-invoke"] = "守玺：声明一种牌名，令 %dest 选择弃一张对应的牌或此【杀】对你无效",
  ["#ty_m__shouxi-discard"] = "守玺：弃置一张%arg，否则此【杀】对 %dest 无效",

  ["$ty_m__shouxi1"] = "天子之位，乃归刘汉！",
  ["$ty_m__shouxi2"] = "吾父功盖寰区，然且不敢篡窃神器。",
}

local U = require "packages.utility.utility"

shouxi:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shouxi.name) and
      data.card.trueName == "slash" and not data.from.dead and
      #player:getTableMark("@$ty_m__shouxi") < #Fk:getAllCardNames("btde", true)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local all_choices = Fk:getAllCardNames("btde", true)
    local choices = table.filter(all_choices, function (name)
      return not table.contains(player:getTableMark("@$ty_m__shouxi"), name)
    end)
    local choice = U.askForChooseCardNames(room, player, choices, 1, 1, shouxi.name,
      "#ty_m__shouxi-invoke::"..data.from.id, all_choices, true)
    if #choice == 1 then
      event:setCostData(self, { tos = { data.from }, choice = choice[1] })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = choice,
      toast = true,
    }
    room:addTableMark(player, "@$ty_m__shouxi", choice)
    if #room:askToDiscard(data.from, {
      min_num = 1,
      max_num = 1,
      pattern = choice,
      skill_name = shouxi.name,
      prompt = "#ty_m__shouxi-discard::"..player.id..":"..choice,
    }) == 0 then
      data:setNullified(player)
    end
  end,
})

return shouxi
