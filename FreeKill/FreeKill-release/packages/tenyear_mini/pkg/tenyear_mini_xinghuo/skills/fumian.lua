
local fumian = fk.CreateSkill {
  name = "ty_m__fumian",
}

Fk:loadTranslationTable{
  ["ty_m__fumian"] = "福绵",
  [":ty_m__fumian"] = "准备阶段，你可以选择一项：1.摸牌阶段摸牌数+1；2.本回合限一次，你使用红色牌可以多选择一个目标。"..
  "若与你上回合选择的选项不同，则该选项数值+2并复原此技能。",

  ["@ty_m__fumian1-turn"] = "福绵 摸牌+",
  ["@ty_m__fumian2-turn"] = "福绵 目标+",
  ["#ty_m__fumian-choose"] = "福绵：你可以为%arg额外指定%arg2个目标",

  ["$ty_m__fumian1"] = "人言吾吉人天相，福寿绵绵。",
  ["$ty_m__fumian2"] = "永理二子，当保大汉血脉长存。",
}

fumian:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fumian.name) and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = {
        "fumian1:::"..(player:getMark("ty_m__fumian2-turn") + 2),
        "fumian2:::"..(player:getMark("ty_m__fumian1-turn") + 2),
      },
      skill_name = fumian.name,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice[7]
    if choice == "1" then
      room:setPlayerMark(player, "@ty_m__fumian1-turn", player:getMark("ty_m__fumian2-turn") + 1)
    else
      room:setPlayerMark(player, "@ty_m__fumian2-turn", player:getMark("ty_m__fumian1-turn") + 1)
    end
    room:setPlayerMark(player, "ty_m__fumian"..choice.."_record", 1)
  end,
})

fumian:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("ty_m__fumian1_record") + player:getMark("ty_m__fumian2_record") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for i = 1, 2 do
      if player:getMark("ty_m__fumian"..i.."_record") > 0 then
        room:setPlayerMark(player, "ty_m__fumian"..i.."_record", 0)
        room:setPlayerMark(player, "ty_m__fumian"..i.."-turn", 2)
      end
    end
  end,
})

fumian:addEffect(fk.DrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@ty_m__fumian1-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + player:getMark("@ty_m__fumian1-turn")
    player.room:setPlayerMark(player, "@ty_m__fumian1-turn", 0)
  end,
})

fumian:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@ty_m__fumian2-turn") > 0 and data.card.color == Card.Red and
      #data:getExtraTargets() > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      skill_name = fumian.name,
      min_num = 1,
      max_num = player:getMark("@ty_m__fumian2-turn"),
      targets = data:getExtraTargets(),
      prompt = "#ty_m__fumian-choose:::"..data.card:toLogString()..":"..player:getMark("@ty_m__fumian2-turn"),
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@ty_m__fumian2-turn", 0)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})

return fumian
