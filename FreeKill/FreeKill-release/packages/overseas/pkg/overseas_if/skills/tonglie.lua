
local tonglie = fk.CreateSkill{
  name = "os__tonglie",
}

Fk:loadTranslationTable{
  ["os__tonglie"] = "同烈",
  [":os__tonglie"] = "你的回合内，其他角色使用牌后，你可以从牌堆中获得一张伤害牌并摸一张牌；"..
  "其他角色的回合内，你不因此技能使用牌后，你可以获得场上一张非伤害牌并使用之，然后摸一张牌。",

  ["#os__tonglie-invoke"] = "同烈：你可以获得一张伤害牌并摸一张牌",
  ["#os__tonglie-choose"] = "同烈：你可以获得场上一张非伤害牌并使用之，然后摸一张牌",
  ["#os__tonglie-use"] = "同烈：请使用这张牌",

  ["$os__tonglie1"] = "红妆可为礼，亦可为护国之甲。",
  ["$os__tonglie2"] = "孙氏家风，素以勇烈闻名。",
}

tonglie:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tonglie.name) then
      if player.room:getCurrent() == player then
        return target ~= player
      elseif player.room:getCurrent() then
        return target == player and
          not (data.extra_data and data.extra_data.os__tonglie) and
          table.find(player.room:getAlivePlayers(false), function (p)
            return table.find(p:getCardIds("ej"), function (id)
              return Fk:getCardById(id).damage_type == nil
            end) ~= nil
          end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:getCurrent() == player then
      return room:askToSkillInvoke(player, {
        skill_name = tonglie.name,
        prompt = "#os__tonglie-invoke",
      })
    else
      local targets = table.filter(room:getAlivePlayers(false), function (p)
        return table.find(p:getCardIds("ej"), function (id)
          return Fk:getCardById(id).damage_type == nil
        end) ~= nil
      end)
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#os__tonglie-choose",
        skill_name = tonglie.name
      })
      if #to > 0 then
        event:setCostData(self, { tos = to })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:getCurrent() == player then
      local card = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).damage_type ~= nil
      end)
      if #card > 0 then
        room:moveCardTo(room:tableRandomPick(card), Card.PlayerHand, player, fk.ReasonJustMove, tonglie.name, nil, false, player)
      end
    else
      local to = event:getCostData(self).tos[1]
      local cards = table.filter(to:getCardIds("ej"), function (id)
        return Fk:getCardById(id).damage_type == nil
      end)
      local card = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { to:toLogString(), cards } } },
        skill_name = tonglie.name,
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, tonglie.name, nil, false, player)
      if table.contains(player:getCardIds("h"), card) then
        local use = room:askToUseRealCard(player, {
          pattern = { card },
          skill_name = tonglie.name,
          prompt = "#os__tonglie-use",
          cancelable = false,
          skip = true,
        })
        if use then
          use.extra_data = use.extra_data or {}
          use.extra_data.os__tonglie = true
          room:useCard(use)
        end
      end
    end
    if not player.dead then
      player:drawCards(1, tonglie.name)
    end
  end,
})

return tonglie
