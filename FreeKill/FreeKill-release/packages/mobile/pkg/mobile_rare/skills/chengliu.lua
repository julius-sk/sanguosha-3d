
---@param room AbstractRoom
---@param player Player
---@param friend string
---@return boolean
local function LinjiangFriend(room, player, friend)
  return (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode")) and
    table.find(room.alive_players, function (p)
      return p.role == player.role and (p.general:endsWith(friend) or p.deputyGeneral:endsWith(friend))
    end) ~= nil
end

local chengliu = fk.CreateSkill {
  name = "mobile__chengliu",
  dynamic_desc = function (self, player, lang)
    if LinjiangFriend(Fk:currentRoom(), player, "battlefield__yanghu") then
      return "mobile__chengliu_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["mobile__chengliu"] = "乘流",
  [":mobile__chengliu"] = "当你使用【杀】或装备牌后，你可以选择一个方向，令自你开始的X名该方向上的角色各摸一张牌并横置"..
  "（X为此技能本回合发动次数，至多为存活角色数），然后对此方向首名未横置的角色造成1点伤害。",

  [":mobile__chengliu_inner"] = "当你使用【杀】或装备牌后，你可以选择一个方向和一个数字，令自你开始的X名该方向上的角色各摸一张牌并横置"..
  "（X为你选择的数字），然后对此方向首名未横置的角色造成1点伤害。",

  ["#mobile__chengliu-invoke"] = "乘流：选择一个方向，令该方向上的角色各摸一张牌并横置，然后对首名未横置角色造成伤害",
  ["#mobile__chengliu-choice"] = "乘流：选择一个数字，令%arg方向上的角色各摸一张牌并横置，然后对首名未横置角色造成伤害",

  ["$mobile__chengliu1"] = "",
  ["$mobile__chengliu2"] = "",
}

chengliu:addAuxActiveSkill("#mobile__chengliu_active", {
  card_num = 0,
  target_num = 0,
  interaction = UI.ComboBox { choices = { "clockwise", "anticlockwise" } },
  target_tip = function (self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if not LinjiangFriend(Fk:currentRoom(), player, "battlefield__yanghu") then
      if to_select == player then
        return "$Selected"
      else
        local n = math.min(player:usedSkillTimes(chengliu.name, Player.HistoryTurn) + 1, #Fk:currentRoom().alive_players)
        if n > 1 then
          if self.interaction.data == "clockwise" then
            for i = 1, n - 1 do
              if to_select == player:getLastAlive(false, i) then
                return "$Selected"
              end
            end
          elseif self.interaction.data == "anticlockwise" then
            for i = 1, n - 1 do
              if to_select == player:getNextAlive(false, i) then
                return "$Selected"
              end
            end
          end
        end
      end
    end
  end,
})

chengliu:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chengliu.name) and
      (data.card.trueName == "slash" or data.card.type == Card.TypeEquip)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = math.min(player:usedSkillTimes(chengliu.name, Player.HistoryTurn) + 1, #room:getAlivePlayers(false))
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mobile__chengliu_active",
      prompt = "#mobile__chengliu-invoke",
    })
    if success and dat then
      if LinjiangFriend(room, player, "battlefield__yanghu") then
        n = room:askToNumber(player, {
          skill_name = chengliu.name,
          prompt = "#mobile__chengliu-choice:::"..dat.interaction,
          min = 1,
          max = #room:getAlivePlayers(false),
        })
      end
      local targets = { player }
      if n > 1 then
        if dat.interaction == "clockwise" then
          for i = 1, n - 1 do
            table.insertIfNeed(targets, player:getLastAlive(false, i))
          end
        elseif dat.interaction == "anticlockwise" then
          for i = 1, n - 1 do
            table.insertIfNeed(targets, player:getNextAlive(false, i))
          end
        end
      end
      event:setCostData(self, { tos = targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        p:drawCards(1, chengliu.name)
      end
      if not p.dead then
        p:setChainState(true)
      end
    end
    local to, choice = player, event:getCostData(self).choice
    if not player.chained and not player.dead then
      room:damage {
        from = player,
        to = player,
        damage = 1,
        skillName = chengliu.name,
      }
      return
    end
    if choice == "clockwise" then
      to = player:getLastAlive()
      while to ~= player do
        if not to.chained then
          room:damage {
            from = player,
            to = to,
            damage = 1,
            skillName = chengliu.name,
          }
          return
        else
          to = to:getLastAlive()
        end
      end
    elseif choice == "anticlockwise" then
      to = player:getNextAlive()
      while to ~= player do
        if not to.chained then
          room:damage {
            from = player,
            to = to,
            damage = 1,
            skillName = chengliu.name,
          }
          return
        else
          to = to:getNextAlive()
        end
      end
    end
  end,
})

return chengliu
