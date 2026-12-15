
local qingshi = fk.CreateSkill {
  name = "sxfy__qingshic",
}

Fk:loadTranslationTable{
  ["sxfy__qingshic"] = "倾世",
  [":sxfy__qingshic"] = "准备阶段，你可以<a href='#RuMoDesc'><font color='red'>入魔</font></a>，令所有角色摸一张牌并展示，" ..
  "你令任意名角色使用以此法摸到的牌且目标由你选择。",

  ["#sxfy__qingshic-invoke"] = "倾世：你可以入魔，令所有角色摸一张牌",
  ["#sxfy__qingshic-choose"] = "倾世：令任意名角色使用以此法摸到的牌，目标由你选择",
  ["#sxfy__qingshic-use"] = "倾世：选择 %dest 使用%arg的目标",
}

qingshi:addAuxActiveSkill("#sxfy__qingshic_active", {
  card_num = 1,
  min_target_num = 1,
  expand_pile = function (self, player)
    if self.from ~= player then
      return { self.card }
    end
    return {}
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select == self.card
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected_cards == 1 then
      local card = Fk:getCardById(self.card)
      return card.skill:targetFilter(self.from, to_select, selected, {}, card, { bypass_distances = true, bypass_times = true })
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected_cards == 1 then
      local card = Fk:getCardById(self.card)
      return card.skill:feasible(self.from, selected, {}, card)
    end
  end,
})

qingshi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingshi.name) and
      player.phase == Player.Start and not player:hasSkill("#rumo", true)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = qingshi.name,
      prompt = "#sxfy__qingshic-invoke",
    }) then
      event:setCostData(self, { tos = player.room:getAlivePlayers(), anim_type = "big" })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "#rumo", nil, false, true)
    local mapper = {}
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead then
        local card = p:drawCards(1, qingshi.name)
        if #card > 0 then
          p:showCards(card)
          mapper[p] = card[1]
        end
      end
    end
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return mapper[p]
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player,{
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = qingshi.name,
      prompt = "#sxfy__qingshic-choose",
      cancelable = true,
    })
    if #tos == 0 then return end
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if not p.dead and table.contains(p:getCardIds("h"), mapper[p]) then
        local card = Fk:getCardById(mapper[p])
        local success, dat = room:askToUseActiveSkill(player, {
          skill_name = "#sxfy__qingshic_active",
          prompt = "#sxfy__qingshic-use::"..p.id..":"..card:toLogString(),
          extra_data = {
            from = p,
            card = mapper[p],
          },
          cancelable = card:getAvailableTargets(p, { bypass_distances = true, bypass_times = true }) == 0,
        })
        if success and dat then
          room:useCard{
            from = p,
            tos = dat.targets,
            card = card,
            extraUse = true,
          }
          if player.dead then return end
        end
      end
    end
  end,
})

return qingshi
