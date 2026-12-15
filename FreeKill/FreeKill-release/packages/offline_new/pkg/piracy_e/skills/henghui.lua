local henghui = fk.CreateSkill {
  name = "mhsj__henghui",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    return "mhsj__henghui_inner:"..math.floor(2^(player:getMark("mhsj__henghui_update")))..
      ":"..math.floor(2^(player:getMark("mhsj__henghui_update") + 1))..
      ":"..5 * math.floor(2^(player:getMark("mhsj__henghui_update")))
  end,
}

Fk:loadTranslationTable{
  ["mhsj__henghui"] = "恒辉",
  [":mhsj__henghui"] = "锁定技，当你变身后，你消耗任意点魔力，获得等量以下效果：<br>"..
  "1.出牌阶段使用【杀】次数+1，【杀】造成的伤害+1；<br>"..
  "2.使用【杀】无距离限制，目标上限+2；<br>"..
  "3.摸五张牌，弃置装备区所有牌。",

  [":mhsj__henghui_inner"] = "锁定技，当你变身后，你消耗任意点魔力，获得等量以下效果：<br>"..
  "1.出牌阶段使用【杀】次数+{1}，【杀】造成的伤害+{1}；<br>"..
  "2.使用【杀】无距离限制，目标上限+{2}；<br>"..
  "3.摸{3}张牌，弃置装备区所有牌。",

  ["#mhsj__henghui-choice"] = "恒辉：消耗至多%arg点魔力，获得等量效果",
  ["mhsj__henghui1"] = "出【杀】次数+%arg，【杀】伤害+%arg",
  ["mhsj__henghui2"] = "【杀】无距离限制，目标数+%arg",
  ["mhsj__henghui3"] = "摸%arg张牌，弃置所有装备",
  ["@mhsj__henghui1"] = "恒辉 次数+",
  ["@mhsj__henghui2"] = "恒辉 目标+",
}

local U = require "packages.offline_new.ofl_util"

henghui:addEffect(U.AfterHenshin, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(henghui.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local result = room:askToChoices(player, {
      choices = {
        "mhsj__henghui1:::"..math.floor(2^(player:getMark("mhsj__henghui_update"))),
        "mhsj__henghui2:::"..math.floor(2^(player:getMark("mhsj__henghui_update") + 1)),
        "mhsj__henghui3:::"..5 * math.floor(2^(player:getMark("mhsj__henghui_update"))),
      },
      min_num = 1,
      max_num = player:getMark("@!mhsj_energy"),
      skill_name = henghui.name,
      prompt = "#mhsj__henghui-choice:::"..player:getMark("@!mhsj_energy"),
      cancelable = true,
    })
    U.costEnergy(player, #result, "mhsj")
    if player.dead then return end
    if table.find(result, function (c)
      return c:startsWith("mhsj__henghui1")
    end) then
      room:addPlayerMark(player, "@mhsj__henghui1", math.floor(2^(player:getMark("mhsj__henghui_update"))))
    end
    if table.find(result, function (c)
      return c:startsWith("mhsj__henghui2")
    end) then
      room:addPlayerMark(player, "@mhsj__henghui2", math.floor(2^(player:getMark("mhsj__henghui_update") + 1)))
    end
    if table.find(result, function (c)
      return c:startsWith("mhsj__henghui3")
    end) then
      player:drawCards(5 * 2^(player:getMark("mhsj__henghui_update")), henghui.name)
      if player.dead then return end
      player:throwAllCards("e", henghui.name)
    end
  end,
})

henghui:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if card.trueName == "slash" and scope == Player.HistoryPhase then
      return player:getMark("@mhsj__henghui1")
    end
  end,
  extra_target_func = function (self, player, skill, card)
    if card.trueName == "slash" then
      return player:getMark("@mhsj__henghui2")
    end
  end,
  bypass_distances = function (self, player, skill, card, to)
    return player:getMark("@mhsj__henghui2") > 0
  end,
})

henghui:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@mhsj__henghui1") > 0 and
      data.card and data.card.trueName == "slash" and data.by_user
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@mhsj__henghui1"))
  end,
})

return henghui
