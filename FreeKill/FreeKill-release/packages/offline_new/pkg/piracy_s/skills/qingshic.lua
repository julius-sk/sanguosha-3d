local qingshi = fk.CreateSkill {
  name = "ofl__qingshic",
}

Fk:loadTranslationTable{
  ["ofl__qingshic"] = "倾世",
  [":ofl__qingshic"] = "准备阶段，你可以<a href='#RuMoDesc'><font color='red'>入魔</font></a>，令所有角色在你的每个准备阶段获得一张【杀】。" ..
  "其他角色使用此【杀】指定唯一目标时，你可以弃置一张牌重新指定目标（无距离限制）。这些【杀】造成伤害后，你摸一张牌。",

  ["@@ofl__qingshic-inhand"] = "倾世",
  ["#ofl__qingshic-invoke"] = "倾世：你可以入魔，令所有角色在你的每个准备阶段获得一张【杀】",
  ["#ofl__qingshic-discard"] = "倾世：你可以弃一张牌，为%arg重新选择目标",
  ["#ofl__qingshic-changeTarget"] = "倾世：请为%arg重新选择目标",

  ["$ofl__qingshic1"] = "身似浮灯，心如嗔火，可叹众生螟蛉，竟相赴死。",
  ["$ofl__qingshic2"] = "无边风月，颠倒人间，不若一晌贪欢，魄散魂消。",
}

qingshi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingshi.name) and
      player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if not player:hasSkill("#rumo", true) then
      if room:askToSkillInvoke(player, {
        skill_name = qingshi.name,
        prompt = "#ofl__qingshic-invoke",
      }) then
        event:setCostData(self, { tos = player.room:getAlivePlayers(), anim_type = "big" })
      else
        return
      end
    end
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "#rumo", nil, false, true)
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead then
        local card = room:getCardsFromPileByRule("slash")
        if #card > 0 then
          room:obtainCard(p, card, false, fk.ReasonJustMove, p, qingshi.name, "@@ofl__qingshic-inhand")
        end
      end
    end
  end,
})

qingshi:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(qingshi.name) and
      data.use:hasMark("@@ofl__qingshic-inhand") and data:isOnlyTarget(data.to) and not player:isNude() and not data.cancelled
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = {}
    local extra_data = {}
    for _, p in ipairs(room.alive_players) do
      if not data.from:isProhibited(p, data.card) and
        data.card.skill:modTargetFilter(data.from, p, {}, data.card, extra_data) then
        table.insert(tos, p)
      end
    end
    local targets, toDiscard = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 1,
      targets = tos,
      pattern = ".",
      skill_name = qingshi.name,
      prompt = "#ofl__qingshic-discard:::" .. data.card:toLogString(),
      cancelable = true,
      will_throw = true,
    })
    if #targets > 0 and #toDiscard > 0 then
      event:setCostData(self, { tos = targets, cards = toDiscard })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:throwCard(event:getCostData(self).cards, qingshi.name, player, player)
    if data.to ~= to and data:cancelCurrentTarget() then
      data:addTarget(to, nil, true)
    end
  end,
})

qingshi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    --实测必须实体牌在处理区时才能发动，太没道理故不采用
    return
      data:hasMark("@@ofl__qingshic-inhand") and
      data.damageDealt and
      player:hasSkill(qingshi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, qingshi.name)
  end,
})

qingshi:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return qingshi
