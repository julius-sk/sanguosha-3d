local juzhan = fk.CreateSkill {
  name = "ty_m__juzhan",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["ty_m__juzhan"] = "拒战",
  [":ty_m__juzhan"] = "转换技，阳：准备阶段或当你成为其他角色使用【杀】的目标后，你可以摸一张牌，然后当前回合角色本回合不能对你使用牌。"..
  "阴：当你使用【杀】指定一名角色为目标后，你可以获得其一张牌，然后你本回合不能再对其使用牌。",

  [":ty_m__juzhan_yang"] = "转换技，<font color=\"#E0DB2F\">转换技，阳：准备阶段或当你成为其他角色使用【杀】的目标后，你可以摸一张牌，" ..
  "然后当前回合角色本回合不能对你使用牌。</font>阴：当你使用【杀】指定一名角色为目标后，你可以获得其一张牌，然后你本回合不能再对其使用牌。",
  [":ty_m__juzhan_yin"] = "转换技，阳：准备阶段或当你成为其他角色使用【杀】的目标后，你可以摸一张牌，然后当前回合角色本回合不能对你使用牌。"..
  "<font color=\"#E0DB2F\">阴：当你使用【杀】指定一名角色为目标后，你可以获得其一张牌，然后你本回合不能再对其使用牌。</font>",

  ["@@ty_m__juzhan-turn"] = "拒战",
  ["#ty_m__juzhan-yang"] = "拒战：你可以摸一张牌，%src 本回合不能对你使用牌",

  ["$ty_m__juzhan1"] = "砍头便砍头，何为怒耶！",
  ["$ty_m__juzhan2"] = "我州但有断头将军，无降将军也！",
}

juzhan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juzhan.name) and player.phase == Player.Start and
      player:getSwitchSkillState(juzhan.name, false) == fk.SwitchYang
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = juzhan.name,
      prompt = "#ty_m__juzhan-yang:"..player.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, juzhan.name)
    if player.dead then return end
    room:addTableMark(player, "@@ty_m__juzhan-turn", player.id)
  end,
})

juzhan:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juzhan.name) and data.card.trueName == "slash" and
      player:getSwitchSkillState(juzhan.name, false) == fk.SwitchYang and
      data.from ~= player and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = juzhan.name,
      prompt = "#ty_m__juzhan-yang:"..data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, juzhan.name)
    if data.from.dead then return end
    room:addTableMark(data.from, "@@ty_m__juzhan-turn", player.id)
  end,
})

juzhan:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juzhan.name) and data.card.trueName == "slash" and
      player:getSwitchSkillState(juzhan.name, false) == fk.SwitchYin and
      not data.to:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = juzhan.name,
      prompt = "#juzhan-yin:"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = juzhan.name,
    })
    room:addTableMark(player, "@@ty_m__juzhan-turn", data.to.id)
    room:obtainCard(player, card, false, fk.ReasonPrey, player, juzhan.name)
  end,
})

juzhan:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and from and table.contains(from:getTableMark("@@ty_m__juzhan-turn"), to.id)
  end,
})

return juzhan
