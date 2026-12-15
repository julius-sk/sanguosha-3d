-- General: tj304__mouguotufengji (谋郭图逢纪)  Skill: tj304__jigong (急攻)
-- adapted from tenyear/pkg/tenyear_ex/skills/jigong.lua (GPL-3.0)
local jigong = fk.CreateSkill {
  name = "tj304__jigong",
}

Fk:loadTranslationTable{
  ["tj304__jigong"] = "急攻",
  [":tj304__jigong"] = "出牌阶段开始时，你可以摸至多三张牌，你和与你同势力的角色此回合首次造成的伤害翻倍。然后你本回合的手牌上限等于你此阶段造成的伤害值，若此伤害值大于等于你摸的牌数，你回复1点体力。",

  ["#tj304__jigong-choice"] = "急攻：摸至多三张牌，本回合手牌上限改为你此阶段造成的伤害值",
  ["@tj304__jigong-turn"] = "急攻",
  ["#tj304__jigong_double"] = "急攻",
}

local function updateMark(room, player)
  room:setPlayerMark(player, "@tj304__jigong-turn",
    string.format("%d/%d", player:getMark("tj304__jigong_draw-turn"), player:getMark("tj304__jigong_damage-turn")))
end

jigong:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jigong.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = {"1", "2", "3", "Cancel"},
      skill_name = jigong.name,
      prompt = "#tj304__jigong-choice",
    })
    local n = tonumber(choice)
    if n then
      event:setCostData(self, {choice = n})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    room:addPlayerMark(player, "tj304__jigong_draw-turn", n)
    room:setPlayerMark(player, "tj304__jigong_active-turn", 1)
    updateMark(room, player)
    player:drawCards(n, jigong.name)
  end,
})

-- the first damage dealt this turn by you / each player of your kingdom is doubled
jigong:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("tj304__jigong_active-turn") == 0 or player.dead or target == nil then return false end
    if target ~= player and target.kingdom ~= player.kingdom then return false end
    return #player.room.logic:getActualDamageEvents(1, function(e)
      return e.data.from == target
    end, Player.HistoryTurn) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(data.damage)
  end,
})

-- recover at the end of that play phase if damage dealt >= cards drawn
jigong:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and not player.dead and
      player:usedSkillTimes(jigong.name, Player.HistoryPhase) > 0 and
      player:getMark("tj304__jigong_damage-turn") >= player:getMark("tj304__jigong_draw-turn") and
      player:isWounded()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = jigong.name,
    }
  end,
})

jigong:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      player:usedSkillTimes(jigong.name, Player.HistoryPhase) > 0 and not player.dead
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "tj304__jigong_damage-turn", data.damage)
    updateMark(room, player)
  end,
})

jigong:addEffect("maxcards", {
  fixed_func = function (self, player)
    if player:getMark("tj304__jigong_active-turn") > 0 then
      return player:getMark("tj304__jigong_damage-turn")
    end
  end,
})

-- AI: the hand limit becomes the damage dealt this phase, so only with a small hand and a slash /
-- damage card to follow up; draw 3 when nearly empty-handed, else 2.
jigong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    local h = player:getHandcardNum()
    local attack = table.find(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" or c.is_damage_card
    end)
    local enemy = table.find(ai.room:getOtherPlayers(player, false), function(p) return ai:isEnemy(p) end)
    if not enemy or h > 3 or (h > 1 and not attack) then return { "Cancel" }, 0 end
    return { h <= 1 and "3" or "2" }, 1
  end,
})

return jigong
