
local fuhan = fk.CreateSkill {
  name = "mobile__fuhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mobile__fuhan"] = "扶汉",
  [":mobile__fuhan"] = "锁定技，游戏开始时，你将五张未登场蜀势力武将牌置于你的武将牌上。"..
  "其他蜀势力角色阵亡后或你的首个准备阶段，你加1点体力上限并选择这些武将牌上的一个技能获得。" ..
  "准备阶段，若你是唯一存活蜀势力角色，你摸X张牌（X为你因此获得过的技能数）。",

  ["@&mobile__fuhan"] = "扶汉",
  ["#mobile__fuhan-choice"] = "扶汉：获得其中一个技能",

  ["$mobile__fuhan1"] = "誓为大汉奋身至死。",
  ["$mobile__fuhan2"] = "匡扶汉室，我等后辈义不容辞。",
}

local U = require "packages.utility.utility"

fuhan:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fuhan.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local generals = room:findGenerals(function (g)
      return Fk.generals[g]:hasKingdom("shu")
    end, 5)
    room:setPlayerMark(player, "@&mobile__fuhan", generals)
  end,
})

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    local skills, generals = {}, {}
    for _, g in ipairs(player:getTableMark("@&mobile__fuhan")) do
      for _, s in ipairs(Fk.generals[g]:getSkillNameList(player.role == "lord" and player.role_shown)) do
        if not player:hasSkill(s, true) then
          table.insert(skills, s)
          table.insert(generals, g)
        end
      end
    end
    if #skills == 0 then return end
    local choice = U.askToChooseSkills(player, {
      skill_name = fuhan.name,
      skills = skills,
      prompt = "#mobile__fuhan-choice",
      min_num = 1,
      max_num = 1,
      generals = generals,
    })[1]
    room:addPlayerMark(player, fuhan.name, 1)
    room:handleAddLoseSkills(player, choice)
  end,
}

fuhan:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(fuhan.name) and player.phase == Player.Start and
      player:usedEffectTimes(self.name, Player.HistoryGame) == 0 then
      local phase_events = player.room.logic:getEventsOfScope(GameEvent.Phase, 1, function (e)
        return e.data.phase == Player.Start and e.data.who == player
      end, Player.HistoryGame)
      return #phase_events == 1 and phase_events[1].data == data
    end
  end,
  on_use = spec.on_use,
})

fuhan:addEffect(fk.Deathed, {
  can_trigger = function (self, event, target, player, data)
    return target ~= player and player:hasSkill(fuhan.name) and
      target.kingdom == "shu"
  end,
  on_use = spec.on_use,
})

fuhan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  priority = 0.999,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuhan.name) and player.phase == Player.Start and
      player.kingdom == "shu" and player:getMark(fuhan.name) > 0 and
      not table.find(player.room:getOtherPlayers(player, false), function (p)
        return p.kingdom == "shu"
      end)
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(player:getMark(fuhan.name), fuhan.name)
  end,
})

fuhan:addLoseEffect(function (self, player, is_death)
  if player:getMark("@&mobile__fuhan") ~= 0 then
    local room = player.room
    room:returnToGeneralPile(player:getMark("@&mobile__fuhan"))
    room:setPlayerMark(player, "@&mobile__fuhan", 0)
  end
end)

return fuhan
