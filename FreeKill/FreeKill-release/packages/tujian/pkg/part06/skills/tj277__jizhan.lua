-- General: tj277__yanliang (颜良)  Skill: tj277__jizhan (急战)
-- adapted from tenyear/tenyear_star/skills/jizhany.lua
local jizhany = fk.CreateSkill {
  name = "tj277__jizhan",
}

Fk:loadTranslationTable{
  ["tj277__jizhan"] = "急战",
  [":tj277__jizhan"] = "当你于回合内使用第一张伤害牌指定目标后，你可令此牌对其中一个目标伤害+2（你本回合每使用过一张非伤害牌，此数值-1）。然后若此牌没有造成伤害，该角色对你造成1点伤害。",

  ["#tj277__jizhan-choose"] = "急战：你可选择其中一名角色令此牌对其造成的伤害+%arg",
  ["#tj277__jizhan-invoke"] = "急战：你可令此牌对 %dest 造成的伤害+%arg",

}

jizhany:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    if
      not (
        target == player and
        player.phase ~= Player.NotActive and
        data.card.is_damage_card and
        data.firstTarget and
        player:hasSkill(jizhany.name)
      )
    then
      return false
    end

    local room = player.room
    local eventId = player:getMark("tj277__jizhan_record-turn")
    if eventId == 0 then
      room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local use = e.data
        if use.from == player and use.card.is_damage_card then
          eventId = e.id
          room:setPlayerMark(player, "tj277__jizhan_record-turn", e.id)
          return true
        end
      end, Player.HistoryTurn)
    end

    return eventId == room.logic:getCurrentEvent().id
  end,
  on_cost = function(self, event, target, player, data)
    local targets = {}
    table.forEach(data.use.tos, function(p)
      if p:isAlive() then
        table.insertIfNeed(targets, p)
      end
    end)

    if #targets == 0 then
      return false
    end

    local room = player.room
    local num = 2 - #room.logic:getEventsOfScope(GameEvent.UseCard, 2, function(e)
      local use = e.data
      return use.from == player and not use.card.is_damage_card
    end, Player.HistoryTurn)
    if num <= 0 then
      return false -- 加成为0时不再询问「伤害+0」
    end

    if #targets > 1 then
      local tos = room:askToChoosePlayers(
        player,
        {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = jizhany.name,
          prompt = "#tj277__jizhan-choose:::" .. num,
        }
      )

      if #tos > 0 then
        event:setCostData(self, { tos = tos, damageIncrease = num })
        return true
      end
    else
      if
        room:askToSkillInvoke(
          player,
          {
            skill_name = jizhany.name,
            prompt = "#tj277__jizhan-invoke::" .. targets[1].id .. ":" .. num
          }
        )
      then
        event:setCostData(self, { tos = targets, damageIncrease = num })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    local damageIncrease = event:getCostData(self).damageIncrease

    data.extra_data = data.extra_data or {}
    data.extra_data.jizhanyMapper = { to, damageIncrease }
  end,
})

jizhany:addEffect(fk.DamageInflicted, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if not (target == player and data.by_user)  then
      return false
    end

    local effect = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    if
      effect and
      (effect.data.extra_data or {}).jizhanyMapper and
      effect.data.extra_data.jizhanyMapper[1] == player
    then
      event:setCostData(self, { damageIncrease = effect.data.extra_data.jizhanyMapper[2] })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(event:getCostData(self).damageIncrease)
  end,
})

jizhany:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      (data.extra_data or {}).jizhanyMapper and
      data.extra_data.jizhanyMapper[1]:isAlive() and
      not data.damageDealt
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(data.extra_data.jizhanyMapper[1], { player })
    player.room:damage{
      from = data.extra_data.jizhanyMapper[1],
      to = player,
      damage = 1,
      skillName = jizhany.name,
    }
  end,
})

-- 只对敌人加伤，且加成至少为1；自己只剩1体力时，只对没手牌（躲不了）的敌人用，免得落空被反伤
local function jizhanWorth(ai, to, num)
  return to ~= nil and num >= 1 and ai:isEnemy(to) and (ai.player.hp > 1 or to:isKongcheng())
end
jizhany:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")  -- "#tj277__jizhan-invoke::id:num"
    return jizhanWorth(ai, ai.room:getPlayerById(tonumber(parts[3])), tonumber(parts[4]) or 0)
  end,
})
jizhany:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local num = tonumber(((ai.data[2] or ""):split(":"))[4]) or 0  -- "#tj277__jizhan-choose:::num"
    local cands = table.filter(ai:getEnabledTargets(), function(p) return jizhanWorth(ai, p, num) end)
    if #cands == 0 then return {}, 0 end
    table.sort(cands, function(a, b)
      if a:getHandcardNum() ~= b:getHandcardNum() then return a:getHandcardNum() < b:getHandcardNum() end
      return a.hp < b.hp
    end)
    return { cands[1] }, num
  end,
})

return jizhany
