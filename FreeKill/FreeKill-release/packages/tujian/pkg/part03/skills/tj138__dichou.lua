-- General: tj138__weiguanyinping (威关银屏)  Skill: 涤仇
-- adapted from tenyear/pkg/tenyear_wei/skills/dichou.lua

local tj138__dichou = fk.CreateSkill{
  name = "tj138__dichou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj138__dichou"] = "涤仇",
  [":tj138__dichou"] = "锁定技，其他角色对你使用牌时获得1枚“仇”标记。你的回合开始时，你废除一个装备栏并获得一名其他角色一张牌，本回合你的攻击范围与出【杀】次数增加此牌名字数。你对有“仇”的角色使用牌时摸一张牌并弃1枚“仇”，你的回合结束时，你对任意名本回合失去过“仇”的角色各造成1点火焰伤害并弃其所有“仇”。",

  ["@tj138__dichou"] = "仇",
  ["#tj138__dichou-abort"] = "涤仇：废除一个装备栏",
  ["#tj138__dichou-prey"] = "涤仇：获得一名角色一张牌，本回合你攻击范围和出【杀】次数增加此牌名字数",
  ["@tj138__dichou_range-turn"] = "涤仇+",
  ["#tj138__dichou-damage"] = "涤仇：对任意名失去“仇”的角色各造成1点火焰伤害！",
}

--实测时机均在指定目标后
tj138__dichou:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj138__dichou.name) then
      if data.from == player then
        return data.firstTarget and table.find(data.use.tos, function(p)
          return p:getMark("@tj138__dichou") > 0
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
        if table.contains(tos, p) and p:getMark("@tj138__dichou") > 0 then
          room:removePlayerMark(p, "@tj138__dichou")
          room:addTableMarkIfNeed(player, "tj138__dichou-turn", p)
          x = x + 1
        end
      end
      if x > 0 then
        player:drawCards(x, tj138__dichou.name)
      end
    else
      room:addPlayerMark(data.from, "@tj138__dichou", 1)
    end
  end,
})

tj138__dichou:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj138__dichou.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = player:getAvailableEquipSlots()
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj138__dichou.name,
      prompt = "#tj138__dichou-abort",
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
      prompt = "#tj138__dichou-prey",
      skill_name = tj138__dichou.name,
      cancelable = false,
    })[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = tj138__dichou.name,
    })
    local n = Fk:getCardById(id):getNameLength()
    room:addPlayerMark(player, "@tj138__dichou_range-turn", n)
    room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, tj138__dichou.name, nil, false, player)
  end,
})

tj138__dichou:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj138__dichou.name) and
      table.find(player.room.alive_players, function(p)
        return p:getMark("@tj138__dichou") > 0 or table.contains(player:getTableMark("tj138__dichou-turn"), p)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@tj138__dichou") > 0 then
        room:addTableMarkIfNeed(player, "tj138__dichou-turn", p)
        room:setPlayerMark(p, "@tj138__dichou", 0)
      end
    end
    local tos = room:askToChoosePlayers(player, {
      targets = player:getTableMark("tj138__dichou-turn"),
      min_num = 1,
      max_num = 20,
      prompt = "#tj138__dichou-damage",
      skill_name = tj138__dichou.name,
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
            skillName = tj138__dichou.name,
          }
        end
      end
    end
  end,
})

tj138__dichou:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@tj138__dichou_range-turn")
  end,
})

-- extra Slash uses this turn (same amount as the attack range bonus)
tj138__dichou:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return player:getMark("@tj138__dichou_range-turn")
    end
  end,
})

return tj138__dichou
