-- General: tj136__mouxiahoushi (谋夏侯氏)  Skill: 樵拾
-- original

local qiaoshi = fk.CreateSkill {
  name = "tj136__qiaoshi",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj136__qiaoshi"] = "樵拾",
  [":tj136__qiaoshi"] = "转换技，当你的体力值变化后，你可以：①摸X张牌，防止你本回合下次受到的伤害；②令一名其他角色交给你X张牌，其本回合使用的下一张牌无效。（X为此技能本回合发动的次数）",

  ["#tj136__qiaoshi-yang"] = "樵拾：你可以摸%arg张牌，防止你本回合下次受到的伤害",
  ["#tj136__qiaoshi-yin"] = "樵拾：你可以令一名其他角色交给你%arg张牌，其本回合使用的下一张牌无效",
  ["#tj136__qiaoshi-give"] = "樵拾：请交给 %src %arg张牌",
  ["@@tj136__qiaoshi_prevent-turn"] = "樵拾 防止伤害",
  ["@@tj136__qiaoshi_nullify-turn"] = "樵拾 牌无效",
}

qiaoshi:addEffect(fk.HpChanged, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaoshi.name) and data.num ~= 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = player:usedSkillTimes(qiaoshi.name, Player.HistoryTurn) + 1
    if player:getSwitchSkillState(qiaoshi.name, false) == fk.SwitchYang then
      if room:askToSkillInvoke(player, {
        skill_name = qiaoshi.name,
        prompt = "#tj136__qiaoshi-yang:::" .. x,
      }) then
        event:setCostData(self, { state = "yang", x = x })
        return true
      end
    else
      local to = room:askToChoosePlayers(player, {
        skill_name = qiaoshi.name,
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        prompt = "#tj136__qiaoshi-yin:::" .. x,
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, { state = "yin", x = x, tos = to })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local in_turn = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true) ~= nil
    if dat.state == "yang" then
      player:drawCards(dat.x, qiaoshi.name)
      if not player.dead and in_turn then
        room:setPlayerMark(player, "@@tj136__qiaoshi_prevent-turn", 1)
      end
    else
      local to = dat.tos[1]
      if not to:isNude() and not player.dead then
        local cards = to:getCardIds("he")
        if #cards > dat.x then
          cards = room:askToCards(to, {
            skill_name = qiaoshi.name,
            min_num = dat.x,
            max_num = dat.x,
            include_equip = true,
            prompt = "#tj136__qiaoshi-give:" .. player.id .. "::" .. dat.x,
            cancelable = false,
          })
        end
        if #cards > 0 then
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, qiaoshi.name, nil, false, to)
        end
      end
      if not to.dead and in_turn then
        room:setPlayerMark(to, "@@tj136__qiaoshi_nullify-turn", 1)
      end
    end
  end,
})

-- prevent the next damage this turn
qiaoshi:addEffect(fk.DamageInflicted, {
  is_delay_effect = true,
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj136__qiaoshi_prevent-turn") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj136__qiaoshi_prevent-turn", 0)
    data:preventDamage()
  end,
})

-- the next card used this turn has no effect
qiaoshi:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj136__qiaoshi_nullify-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj136__qiaoshi_nullify-turn", 0)
    data:setNullified()
  end,
})

-- ①摸牌+防伤：总是发动；②选牌最多的敌人交牌（其下一张牌无效）
qiaoshi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
qiaoshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and not p:isNude() and (best == nil or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return qiaoshi
