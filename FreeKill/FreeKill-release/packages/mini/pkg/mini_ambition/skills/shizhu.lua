local shizhu = fk.CreateSkill {
  name = "shizhu",
  tags = { Skill.GrowUp },
}

Fk:loadTranslationTable{
  ["shizhu"] = "誓诛",
  [":shizhu"] = "<a href='GrowUpSkill'>成器（2）</a>，准备阶段，若你已受伤，或你进入濒死状态时，你回复1点体力，然后选择未执行过的一项："..
  "1.〖勠仇〗增加“出牌阶段限一次”时机；2.本局游戏你使用的【杀】可以额外指定一个目标。进学：你累计造成3点伤害。",

  ["@shizhu_growup"] = "誓诛 进学",

  ["shizhu1"] = "“勠仇”增加“出牌阶段限一次”时机",
  ["shizhu2"] = "本局游戏你使用【杀】可额外指定一个目标",
  ["#shizhu-choose"] = "你可以为%arg额外指定一个目标",

  ["$shizhu1"] = "夫仇未报，妾岂敢独生？",
  ["$shizhu2"] = "夫君有灵，可见妾此心。",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.general == "miniamb__xushi" then
      player.general = "miniamb2__xushi"
      room:broadcastProperty(player, "general")
    elseif player.deputyGeneral == "miniamb__xushi" then
      player.deputyGeneral = "miniamb2__xushi"
      room:broadcastProperty(player, "deputyGeneral")
    end
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = shizhu.name,
    }
    if player.dead then return end
    local choices = {}
    for i = 1, 2 do
      if not table.contains(player:getTableMark("shizhu_choices"), i) then
        table.insert(choices, "shizhu"..i)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = shizhu.name,
    })
    room:addTableMark(player, "shizhu_choices", tonumber(choice[7]))
    if player:usedSkillTimes(shizhu.name, Player.HistoryGame) < 2 then
      room:setPlayerMark(player, "@shizhu_growup", 3)
    end
  end,
}

shizhu:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shizhu.name) and player.phase == Player.Start and
      player:isWounded() and
      player:usedSkillTimes(shizhu.name, Player.HistoryGame) < 2 and player:getMark("@shizhu_growup") == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

shizhu:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shizhu.name) and
      player:usedSkillTimes(shizhu.name, Player.HistoryGame) < 2 and player:getMark("@shizhu_growup") == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

shizhu:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("shizhu_choices"), 2) and
      data.card.trueName == "slash" and #data:getExtraTargets() > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = data:getExtraTargets(),
      skill_name = shizhu.name,
      prompt = "#shizhu-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos[1])
  end,
})

shizhu:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(shizhu.name, true) and
      player:usedSkillTimes(shizhu.name, Player.HistoryGame) < 2
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@shizhu_growup", data.damage)
    if player:getMark("@shizhu_growup") == 0 then
      if player.general == "miniamb2__xushi" then
        player.general = "miniamb__xushi"
        room:broadcastProperty(player, "general")
      elseif player.deputyGeneral == "miniamb2__xushi" then
        player.deputyGeneral = "miniamb__xushi"
        room:broadcastProperty(player, "deputyGeneral")
      end
    end
  end,
})

shizhu:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@shizhu_growup", 0)
  if player.general == "miniamb2__xushi" then
    player.general = "miniamb__xushi"
    room:broadcastProperty(player, "general")
  elseif player.deputyGeneral == "miniamb2__xushi" then
    player.deputyGeneral = "miniamb__xushi"
    room:broadcastProperty(player, "deputyGeneral")
  end
end)

return shizhu
