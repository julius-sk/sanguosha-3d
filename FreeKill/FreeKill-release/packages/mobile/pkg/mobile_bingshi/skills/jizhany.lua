
local jizhany = fk.CreateSkill{
  name = "m_shi__jizhany",
}

Fk:loadTranslationTable{
  ["m_shi__jizhany"] = "急战",
  [":m_shi__jizhany"] = "出牌阶段内，你对一名角色每连续使用两张牌后，你可以摸一张牌并令手牌上限-X"..
  "（X为你手牌中的“急战”牌数），然后若你手牌上限为0，你受到1点伤害（因此进入濒死状态则回复体力至1点），令你下次造成伤害+1并重置手牌上限。",

  ["#m_shi__jizhany-invoke"] = "急战：你可以摸一张牌并减少手牌上限",
  ["@@m_shi__jizhany-inhand"] = "急战",
  ["@m_shi__jizhany"] = "急战 造成伤害+",

  ["$m_shi__jizhany1"] = "",
  ["$m_shi__jizhany2"] = "",
}

jizhany:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(jizhany.name) and player.phase == Player.Play then
      local yes = false
      player.room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
        if e.data ~= data and e.data.from == player then
          if table.hasIntersection(e.data.tos, data.tos) and
            not (e.data.extra_data or {}).m_shi__jizhany then
            yes = true
          end
          return true
        end
      end, nil, Player.HistoryPhase)
      return yes
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jizhany.name,
      prompt = "#m_shi__jizhany-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.m_shi__jizhany = true
    player:drawCards(1, jizhany.name, nil, "@@m_shi__jizhany-inhand")
    if player.dead then return end
    local n = #table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@m_shi__jizhany-inhand") > 0
    end)
    if n > 0 then
      room:addPlayerMark(player, jizhany.name, n)
      if player:getMaxCards() == 0 then
        room:damage {
          to = player,
          damage = 1,
          skillName = jizhany.name,
        }
        if player.dead then return end
        room:addPlayerMark(player, "@m_shi__jizhany", 1)
        room:setPlayerMark(player, jizhany.name, 0)
      end
    end
  end,
})

jizhany:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@m_shi__jizhany") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@m_shi__jizhany"))
    player.room:setPlayerMark(player, "@m_shi__jizhany", 0)
  end,
})

jizhany:addEffect(fk.EnterDying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.damage and data.damage.skillName == jizhany.name and
      player.hp < 1 and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1 - player.hp,
      recoverBy = player,
      skillName = jizhany.name,
    }
  end,
})

jizhany:addEffect("maxcards", {
  correct_func = function (self, player)
    return -player:getMark(jizhany.name)
  end,
})

return jizhany
