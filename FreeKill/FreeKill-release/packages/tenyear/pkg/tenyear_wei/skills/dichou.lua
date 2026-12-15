local dichou = fk.CreateSkill{
  name = "dichou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["dichou"] = "涤仇",
  [":dichou"] = "锁定技，其他角色对你使用牌时获得一个“仇”标记。"..
  "你的回合开始时，废除一个装备栏并获得一名其他角色一张牌，本回合你攻击范围与出【杀】次数增加此牌名字数。"..
  "你对有“仇”的角色使用牌时摸一张牌并移去一个“仇”。"..
  "你的回合结束时，移去所有“仇”并对任意名本回合失去“仇”的角色各造成1点火焰伤害。",

  ["@dichou"] = "仇",
  ["#dichou-abort"] = "涤仇：废除一个装备栏",
  ["#dichou-prey"] = "涤仇：获得一名角色一张牌，本回合你攻击范围和出【杀】次数增加此牌名字数",
  ["@dichou_range-turn"] = "涤仇+",
  ["#dichou-damage"] = "涤仇：对任意名失去“仇”的角色各造成1点火焰伤害！",

  ["$dichou1"] = "不绣鸳鸯绣露布，一刀明月一刀秋！",
  ["$dichou2"] = "枪作钗，甲为裳，何须对镜贴花黄！",
}

--实测时机均在指定目标后
dichou:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(dichou.name) then
      if data.from == player then
        return data.firstTarget and table.find(data.use.tos, function(p)
          return p:getMark("@dichou") > 0
        end)
      else
        return not data.from.dead and data.to == player
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.from == player then
      --重复目标？
      local tos = data.use.tos
      local x = 0
      for _, p in ipairs(room.alive_players) do
        if table.contains(tos, p) and p:getMark("@dichou") > 0 then
          room:removePlayerMark(p, "@dichou")
          room:addTableMarkIfNeed(player, "dichou-turn", p)
          x = x + 1
        end
      end
      if x > 0 then
        player:drawCards(x, dichou.name)
      end
    else
      room:addPlayerMark(data.from, "@dichou", 1)
    end
  end,
})

dichou:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dichou.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = player:getAvailableEquipSlots()
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = dichou.name,
      prompt = "#dichou-abort",
      cancelable = false,
    })
    room:abortPlayerArea(player, choice)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and not p:isNude()
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#dichou-prey",
      skill_name = dichou.name,
      cancelable = false,
    })[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = dichou.name,
    })
    local n = Fk:getCardById(id):getNameLength()
    room:addPlayerMark(player, "@dichou_range-turn", n)
    room:addPlayerMark(player, MarkEnum.SlashResidue .. "-turn", n)
    room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, dichou.name, nil, false, player)
  end,
})

dichou:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dichou.name) and
      table.find(player.room.alive_players, function(p)
        return p:getMark("@dichou") > 0 or table.contains(player:getTableMark("dichou-turn"), p)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@dichou") > 0 then
        room:addTableMarkIfNeed(player, "dichou-turn", p)
        room:setPlayerMark(p, "@dichou", 0)
      end
    end
    local tos = room:askToChoosePlayers(player, {
      targets = player:getTableMark("dichou-turn"),
      min_num = 1,
      max_num = 20,
      prompt = "#dichou-damage",
      skill_name = dichou.name,
      cancelable = false,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      for _, p in ipairs(tos) do
        if not p.dead then
          room:damage{
            from = player,
            to = p,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = dichou.name,
          }
        end
      end
    end
  end,
})

dichou:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@dichou_range-turn")
  end,
})

return dichou
