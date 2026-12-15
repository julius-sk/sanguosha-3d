-- General: 杜夫人 (tj064__dufuren)
-- Skill: 异色 (tj064__yise)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yise.lua

local yise = fk.CreateSkill{
  name = "tj064__yise",
}

Fk:loadTranslationTable{
  ["tj064__yise"] = "异色",
  [":tj064__yise"] = "当其他角色获得你的牌后，若包含：红色牌，你可以摸一张牌或令其回复1点体力；黑色牌，其下次受到【杀】的伤害+1。",

  ["#tj064__yise-choice"] = "异色：%dest 获得了你的红色牌，你可以选择一项",
  ["tj064__yise_draw"] = "摸一张牌",
  ["tj064__yise_recover"] = "令其回复1点体力",
  ["@tj064__yise"] = "异色",
}

yise:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yise.name) then
      for _, move in ipairs(data) do
        if move.from == player and move.to and move.to ~= player and not move.to.dead and
          move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              Fk:getCardById(info.cardId).color ~= Card.NoColor then
              return true
            end
          end
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local list = {}
    for _, move in ipairs(data) do
      if move.from == player and move.to and move.to ~= player and not move.to.dead and
        move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            Fk:getCardById(info.cardId).color ~= Card.NoColor then
            list[move.to] = list[move.to] or {}
            table.insertIfNeed(list[move.to], Fk:getCardById(info.cardId).color)
          end
        end
      end
    end
    for _, p in ipairs(room:getAlivePlayers()) do
      if not player:hasSkill(yise.name) then break end
      if not p.dead and list[p] then
        event:setCostData(self, { extra_data = { p, list[p] } })
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self).extra_data
    local to, colors = dat[1], dat[2]
    local choice
    if table.contains(colors, Card.Red) then
      local choices = { "tj064__yise_draw" }
      if to:isWounded() then
        table.insert(choices, "tj064__yise_recover")
      end
      table.insert(choices, "Cancel")
      choice = room:askToChoice(player, {
        choices = choices,
        skill_name = yise.name,
        prompt = "#tj064__yise-choice::"..to.id,
      })
      if choice == "Cancel" then choice = nil end
    end
    local black = table.contains(colors, Card.Black)
    if choice or black then
      event:setCostData(self, { tos = { to }, choice = choice, extra_data = black })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    if dat.choice == "tj064__yise_draw" then
      player:drawCards(1, yise.name)
    elseif dat.choice == "tj064__yise_recover" and not to.dead and to:isWounded() then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = yise.name,
      }
    end
    if dat.extra_data and not to.dead then
      room:addPlayerMark(to, "@tj064__yise", 1)
    end
  end,
})

yise:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj064__yise") > 0 and data.card and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@tj064__yise"))
    player.room:setPlayerMark(player, "@tj064__yise", 0)
  end,
})

-- AI：拿到红牌的是受伤队友就让其回血，否则自己摸一张
yise:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local parts = (ai.data[6] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if to and ai:isFriend(to) and table.contains(choices, "tj064__yise_recover") then
      return { "tj064__yise_recover" }, 1
    end
    return { "tj064__yise_draw" }, 1
  end,
})

return yise
