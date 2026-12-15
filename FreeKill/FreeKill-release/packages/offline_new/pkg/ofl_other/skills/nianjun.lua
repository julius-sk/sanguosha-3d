
local nianjun = fk.CreateSkill {
  name = "nianjun",
}

Fk:loadTranslationTable{
  ["nianjun"] = "念君",
  [":nianjun"] = "结束阶段，你可以<a href='#ConnectCards'>连接</a>你和任意名其他角色各一张手牌；有连接牌的角色对彼此使用牌无次数限制。"..
  "每回合最先失去连接牌的角色失去1点体力。",

  ["#nianjun-choose"] = "念君：你可以连接你和任意名角色各一张手牌",
}

local U = require "packages.utility.utility"

nianjun:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(nianjun.name) and player.phase == Player.Finish and
      not player:isKongcheng() and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = nianjun.name,
      prompt = "#nianjun-choose",
    })
    if #tos > 0 then
      table.insert(tos, player)
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    for _, p in ipairs(tos) do
      if not p:isKongcheng() then
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "h",
          skill_name = nianjun.name,
        })
        U.connectCards(room, id)
      end
    end
  end,
})

nianjun:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    if card and to and
      table.find(player:getCardIds("h"), function (id)
        return U.isConnectedCard(id)
      end) and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill(nianjun.name)
      end) then
      return table.find(to:getCardIds("h"), function (id)
        return U.isConnectedCard(id)
      end)
    end
  end,
})

nianjun:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(nianjun.name) and
      player:usedSkillTimes(nianjun.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand and info.beforeCard:getMark(U.ConnectedMark) > 0 then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.from then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and info.beforeCard:getMark(U.ConnectedMark) > 0 then
            if not move.from.dead then
              room:doIndicate(player, { move.from })
              room:loseHp(move.from, 1, nianjun.name, move.from)
            end
            return
          end
        end
      end
    end
  end,
})

return nianjun
