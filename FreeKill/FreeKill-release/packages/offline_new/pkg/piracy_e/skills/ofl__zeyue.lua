local ofl__zeyue = fk.CreateSkill {
  name = "ofl__zeyue",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["ofl__zeyue"] = "迮阅",
  [":ofl__zeyue"] = "限定技，回合开始时，你可以令一名于你上个回合结束后对你适成过伤害的其他角色获得<a href=':ofl__zeyue_nijie'>“逆节”标记</a>，"..
  "并选择其一个武将技能，该技能失效直到其移去<a href=':ofl__zeyue_nijie'>“逆节”标记</a>。",

  ["#ofl__zeyue-choose"] = "迮阅：令一名角色失去一个技能，其每轮视为对你使用【杀】，对你造成伤害后恢复失去的技能",
  ["#ofl__zeyue-choice"] = "迮阅：选择令 %dest 失去的一个技能",
  ["@ofl__zeyue_nijie"] = "逆节",

  [":ofl__zeyue_nijie"] = "每轮结束时，你视为对令你获得“逆节”标记的角色依次使用X张无距离限制的【杀】，若此【杀】对其造成过伤害，"..
  "所有结算完成后，你移去“逆节”（X为你获得该标记的轮数）",

  ["$ofl__zeyue1"] = "以令相迮，束阀阅之家。",
  ["$ofl__zeyue2"] = "以正相争，清朝野之妒。",
}

ofl__zeyue:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(ofl__zeyue.name) and
        player:usedSkillTimes(ofl__zeyue.name, Player.HistoryGame) == 0 then
      local end_id = 1
      player.room.logic:getEventsByRule(GameEvent.Turn, 1, function(e)
        if e.end_id ~= -1 and e.data.who == player then
          end_id = e.end_id
          return true
        end
      end, end_id)
      local optional = {}
      player.room.logic:getActualDamageEvents(1, function(e)
        local damage = e.data
        if damage.to == player and damage.from and not damage.from.dead and damage.from ~= player then
          table.insertIfNeed(optional, damage.from)
        end
      end, nil, end_id)
      if #optional == 0 then return end
      local targets = {}
      for _, p in ipairs(optional) do
        local skills = Fk.generals[p.general]:getSkillNameList(true)
        if p.deputyGeneral ~= "" then
          table.insertTableIfNeed(skills, Fk.generals[p.deputyGeneral]:getSkillNameList(true))
        end
        for _, s in ipairs(skills) do
          if p:hasSkill(s, true) then
            table.insert(targets, p)
            break
          end
        end
      end
      if #targets > 0 then
        event:setCostData(self, { tos = targets })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = event:getCostData(self).tos,
      skill_name = ofl__zeyue.name,
      prompt = "#ofl__zeyue-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choices = {}
    local skills = Fk.generals[to.general]:getSkillNameList(true)
    if to.deputyGeneral ~= "" then
      table.insertTableIfNeed(skills, Fk.generals[to.deputyGeneral]:getSkillNameList(true))
    end
    for _, s in ipairs(skills) do
      if to:hasSkill(s, true) then
        table.insert(choices, s)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = ofl__zeyue.name,
      prompt = "#ofl__zeyue-choice::" .. to.id,
      detailed = true,
    })
    room:setPlayerMark(to, "@ofl__zeyue_nijie", choice)
    room:addTableMark(player, "ofl__zeyue_record", { to.id, choice, 1 })
    room:invalidateSkill(to, choice)
  end,
})
ofl__zeyue:addEffect(fk.RoundEnd, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("ofl__zeyue_record") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("ofl__zeyue_record")
    for _, dat in ipairs(mark) do
      for i = 1, dat[3], 1 do
        local from = room:getPlayerById(dat[1])
        if from.dead or player.dead then break end
        local slash = Fk:cloneCard("slash")
        slash.skillName = ofl__zeyue.name
        dat[4] = player.id
        local use = {
          from = from,
          tos = { player },
          card = slash,
          extraUse = true,
          extra_data = {
            ofl__zeyue_data = dat,
            bypass_distances = true,
          }
        }
        room:useCard(use)
        dat[4] = use.extra_data.ofl__zeyue_data[4]
      end
      if player.dead then return end
      local damage_dat = room.logic:getActualDamageEvents(1, function(e)
        return e.data.card ~= nil and e.data.card.skillName == ofl__zeyue.name and e.data.to == player
            and e.data.from == room:getPlayerById(dat[1])
      end, Player.HistoryRound)
      if #damage_dat > 0 then
        room:validateSkill(room:getPlayerById(dat[1]), dat[2])
        room:setPlayerMark(room:getPlayerById(dat[1]), "@ofl__zeyue_nijie", 0)
        dat[4] = 0
      end
    end
    for i = #mark, 1, -1 do
      local dat = mark[i]
      if room:getPlayerById(dat[1]).dead or dat[4] == 0 then
        table.remove(mark, i)
      else
        dat[3] = dat[3] + 1
      end
    end
    if #mark > 0 then
      room:setPlayerMark(player, "ofl__zeyue_record", mark)
    end
  end,
})

return ofl__zeyue
