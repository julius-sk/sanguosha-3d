
local kuifa = fk.CreateSkill {
  name = "ofl__kuifa",
}

Fk:loadTranslationTable{
  ["ofl__kuifa"] = "馈伐",
  [":ofl__kuifa"] = "你使用伤害牌指定多个目标时，你可以选择一项：<br>"..
  "1.若目标数小于存活角色数，你可以令你本回合使用【杀】次数+1；<br>"..
  "2.若目标数不小于你的体力值，你可以摸不为此牌目标的其他角色数张牌。<br>"..
  "乘势：此牌不可响应。<br>"..
  "背水：你失去X点体力（X为你背水次数）。",

  ["ofl__kuifa_slash"] = "使用【杀】次数+1",
  ["ofl__kuifa_draw"] = "摸%arg张牌",
  ["ofl__kuifa_beishui"] = "背水：失去%arg点体力",
}

kuifa:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuifa.name) and
      data.card.is_damage_card and data.firstTarget and #data.use.tos > 1 and
      (#data.use.tos < #player.room.alive_players or
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not table.contains(data.use.tos, p)
      end))
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    if #data.use.tos < #room.alive_players then
      table.insert(choices, "ofl__kuifa_slash")
    end
    local n = #table.filter(room:getOtherPlayers(player, false), function (p)
      return not table.contains(data.use.tos, p)
    end)
    if n > 0 then
      table.insert(choices, "ofl__kuifa_draw:::"..n)
    end
    if #choices > 1 then
      table.insert(choices, "ofl__kuifa_beishui:::"..(1 + player:getMark(kuifa.name)))
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = kuifa.name,
      all_choices = { "ofl__kuifa_slash", "ofl__kuifa_draw:::"..n, "ofl__kuifa_beishui:::"..(1 + player:getMark(kuifa.name)), "Cancel" },
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local n = #table.filter(room:getOtherPlayers(player, false), function (p)
      return not table.contains(data.use.tos, p)
    end)
    if #data.use.tos < #room.alive_players and n > 0 then
      data:setDisresponsive()
    end
    if choice:startsWith("ofl__kuifa_beishui") then
      room:addPlayerMark(player, kuifa.name, 1)
      room:loseHp(player, player:getMark(kuifa.name), kuifa.name, player)
    end
    if not choice:startsWith("ofl__kuifa_draw") then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", 1)
    end
    if choice ~= "ofl__kuifa_slash" and not player.dead then
      player:drawCards(n, kuifa.name)
    end
  end,
})

return kuifa
