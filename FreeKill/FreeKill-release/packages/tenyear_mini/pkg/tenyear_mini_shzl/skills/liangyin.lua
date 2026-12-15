
local liangyin = fk.CreateSkill {
  name = "ty_m__liangyin",
}

Fk:loadTranslationTable{
  ["ty_m__liangyin"] = "良姻",
  [":ty_m__liangyin"] = "当有牌移出游戏时，你可以令至多等量名角色各摸一张牌；"..
  "当有牌从游戏外加入任意角色的手牌时，你可以令至多等量名角色各弃置一张牌。",

  ["#ty_m__liangyin-drawcard"] = "良姻：你可以令至多%arg名角色各摸一张牌",
  ["#ty_m__liangyin-discard"] = "良姻：你可以令至多%arg名角色各弃置一张牌",

  ["$ty_m__liangyin1"] = "结得良姻，固吴基业。",
  ["$ty_m__liangyin2"] = "君恩之命，妾身良姻之福。",
}

liangyin:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(liangyin.name) then
      for _, move in ipairs(data) do
        if move.toArea == Card.PlayerSpecial then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea ~= Card.PlayerSpecial then
              return true
            end
          end
        end
        if move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerSpecial then
              return table.find(player.room.alive_players, function(p)
                return not p:isNude()
              end)
            end
          end
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local n1, n2 = 0, 0
    for _, move in ipairs(data) do
      if move.toArea == Card.PlayerSpecial then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea ~= Card.PlayerSpecial then
            n1 = n1 + 1
          end
        end
      end
      if move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerSpecial then
            n2 = n2 + 1
          end
        end
      end
    end
    for i, n in ipairs({ n1, n2 }) do
      if player:hasSkill(liangyin.name) then
        if n > 0 and
          (i == 1 or table.find(player.room.alive_players, function(p)
            return not p:isNude()
          end)) then
          event:setCostData(self, { choice = i == 1 and "drawcard" or "discard", n = n })
          self:doCost(event, target, player, data)
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local n = event:getCostData(self).n
    local targets
    if choice == "drawcard" then
      targets = room.alive_players
    elseif choice == "discard" then
      targets = table.filter(room.alive_players, function(p)
        return not p:isNude()
      end)
    end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = targets,
      skill_name = liangyin.name,
      prompt = "#ty_m__liangyin-"..choice..":::"..n,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    local choice = event:getCostData(self).choice
    if choice == "drawcard" then
      room:notifySkillInvoked(player, liangyin.name, "support")
      player:broadcastSkillInvoke(liangyin.name)
      for _, p in ipairs(tos) do
        if not p.dead then
          p:drawCards(1, liangyin.name)
        end
      end
    elseif choice == "discard" then
      room:notifySkillInvoked(player, liangyin.name, "control")
      player:broadcastSkillInvoke(liangyin.name)
      for _, p in ipairs(tos) do
        if not p.dead then
          room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = liangyin.name,
            cancelable = false,
          })
        end
      end
    end
  end,
})

return liangyin
