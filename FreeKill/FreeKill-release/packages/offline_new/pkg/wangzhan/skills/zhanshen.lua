
local zhanshen = fk.CreateSkill {
  name = "wzzz__zhanshen",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) ~= 0 then
      local ret = {}
      for i = 1, 4 do
        if table.contains(player:getTableMark(self.name), i) then
          table.insert(ret,"<font color=\'#E0DB2F\'>"..i.."."..Fk:translate("wzzz__zhanshen_"..i).."</font>")
        else
          table.insert(ret, i.."."..Fk:translate("wzzz__zhanshen_"..i))
        end
      end
      return "wzzz__zhanshen_inner:"..table.concat(ret, "；<br>")
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__zhanshen"] = "战神",
  [":wzzz__zhanshen"] = "锁定技，准备阶段，你选择一项未获得过的效果获得，直到本局结束：<br>"..
  "1.摸牌阶段，多摸一张牌；<br>"..
  "2.使用【杀】造成伤害+1；<br>"..
  "3.使用【杀】可以额外选择一个目标；<br>"..
  "4.出牌阶段，你可以多使用一张【杀】。",

  [":wzzz__zhanshen_inner"] = "锁定技，准备阶段，你选择一项未获得过的效果获得，直到本局结束：<br>{1}。",

  ["#wzzz__zhanshen-choice"] = "战神：选择一项效果，本局游戏永久获得",
  ["wzzz__zhanshen_1"] = "摸牌阶段，多摸一张牌",
  ["wzzz__zhanshen_2"] = "使用【杀】造成伤害+1",
  ["wzzz__zhanshen_3"] = "使用【杀】可以额外选择一个目标",
  ["wzzz__zhanshen_4"] = "出牌阶段，你可以多使用一张【杀】",
  ["#wzzz__zhanshen-choose"] = "战神：你可以为此%arg增加一个目标",

  ["$wzzz__zhanshen1"] = "战神降世，神威再临！",
  ["$wzzz__zhanshen2"] = "战神既出，谁与争锋！",
}

zhanshen:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhanshen.name) and player.phase == Player.Start and
      #player:getTableMark(zhanshen.name) < 4
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = table.map(table.filter({ 1, 2, 3, 4 }, function(n)
      return not table.contains(player:getTableMark(zhanshen.name), n)
    end), function(n)
      return "wzzz__zhanshen_"..n
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = zhanshen.name,
      prompt = "#wzzz__zhanshen-choice",
    })
    room:addTableMark(player, zhanshen.name, tonumber(choice[16]))
    if choice == "wzzz__zhanshen_4" then
      room:addPlayerMark(player, MarkEnum.SlashResidue, 1)
    end
  end,
})

zhanshen:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark(zhanshen.name), 1)
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})

zhanshen:addEffect(fk.PreCardUse, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark(zhanshen.name), 2) and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

zhanshen:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark(zhanshen.name), 3) and data.card.trueName == "slash" and
      #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data:getExtraTargets(),
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__zhanshen-choose:::"..data.card:toLogString(),
      skill_name = zhanshen.name,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})

return zhanshen
