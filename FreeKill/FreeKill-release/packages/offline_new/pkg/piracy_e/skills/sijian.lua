
local sijian = fk.CreateSkill {
  name = "ofl_shi__sijian",
}

Fk:loadTranslationTable {
  ["ofl_shi__sijian"] = "死谏",
  [":ofl_shi__sijian"] = "每回合限一次，当你失去最后一张手牌后，或当你进入濒死状态时，你可以选择一项：" ..
  "1.选择一名其他角色，其本轮使用牌后需弃置一张牌；2.令当前回合角色摸三张牌。" ..
  "若此时没有角色处于濒死状态，你可以背水：失去1点体力。",

  ["ofl_shi__sijian_discard"] = "令一名角色本轮使用牌后需弃一张牌",
  ["ofl_shi__sijian_draw"] = "%dest摸三张牌",
  ["ofl_shi__sijian_beishui"] = "背水：失去1点体力",
  ["#ofl_shi__sijian-choose"] = "死谏：令一名角色本轮使用牌后需弃一张牌",
  ["@@ofl_shi__sijian-round"] = "死谏",

  ["$ofl_shi__sijian1"] = "若可劝得主公，丰死之无悔！",
  ["$ofl_shi__sijian2"] = "郁积于心，丰不吐不快！",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if #room:getOtherPlayers(player, false) > 0 then
      table.insert(choices, "ofl_shi__sijian_discard")
    end
    if room:getCurrent() and not room:getCurrent().dead then
      table.insert(choices, "ofl_shi__sijian_draw::" .. room:getCurrent().id)
    end
    if #choices == 2 and not table.find(room.alive_players, function(p)
        return p.dying
      end) then
      table.insert(choices, "ofl_shi__sijian_beishui:::" .. player:getMark(sijian.name))
    end

    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = sijian.name,
      all_choices = {
        "ofl_shi__sijian_discard",
        "ofl_shi__sijian_draw::" .. room.current.id,
        "ofl_shi__sijian_beishui:::" .. player:getMark(sijian.name),
      },
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice:startsWith("ofl_shi__sijian_beishui") then
      room:loseHp(player, 1, sijian.name)
    end
    if not choice:startsWith("ofl_shi__sijian_draw") and
      #room:getOtherPlayers(player, false) > 0 and not player.dead then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = sijian.name,
        prompt = "#ofl_shi__sijian-choose",
        cancelable = false,
      })[1]
      room:addPlayerMark(to, "@@ofl_shi__sijian-round", 1)
    end
    if choice ~= "ofl_shi__sijian_discard" and room:getCurrent() and not room:getCurrent().dead then
      room:getCurrent():drawCards(3, sijian.name)
    end
  end,
}

sijian:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(sijian.name) and player:isKongcheng() and
      player:usedSkillTimes(sijian.name, Player.HistoryTurn) == 0 and
      (#player.room:getOtherPlayers(player, false) > 0 or
      (player.room:getCurrent() and not player.room:getCurrent().dead)) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

sijian:addEffect(fk.EnterDying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sijian.name) and
      player:usedSkillTimes(sijian.name, Player.HistoryTurn) == 0 and
      (#player.room:getOtherPlayers(player, false) > 0 or
      (player.room:getCurrent() and not player.room:getCurrent().dead))
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

sijian:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@ofl_shi__sijian-round") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = sijian.name,
      cancelable = false,
    })
  end,
})

return sijian
