-- General: tj040__moucaoang (谋曹昂)  Skill: 丰愍
-- adapted from tenyear/pkg/tenyear_mou/skills/fengmin.lua (draw part); the round-start distance part is original

local fengmin = fk.CreateSkill {
  name = "tj040__fengmin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj040__fengmin"] = "丰愍",
  [":tj040__fengmin"] = "锁定技，每轮开始时，你指定一名其他角色，你与该角色本局游戏的距离始终为1。每回合限一次，有角色失去装备区的牌后，你摸其装备区空位数张牌。",

  ["#tj040__fengmin-choose"] = "丰愍：请指定一名其他角色，本局游戏你与其的距离始终为1",
  ["@@tj040__fengmin"] = "丰愍",
}

fengmin:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fengmin.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not table.contains(player:getTableMark("tj040__fengmin"), p.id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not table.contains(player:getTableMark("tj040__fengmin"), p.id)
    end)
    local to = room:askToChoosePlayers(player, {
      skill_name = fengmin.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj040__fengmin-choose",
      cancelable = false,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMarkIfNeed(player, "tj040__fengmin", to.id)
    room:addTableMarkIfNeed(to, "@@tj040__fengmin", player.id)
  end,
})

fengmin:addEffect("distance", {
  fixed_func = function(self, from, to)
    if from:hasSkill(fengmin.name) and table.contains(from:getTableMark("tj040__fengmin"), to.id) then
      return 1
    end
  end,
})

fengmin:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(fengmin.name) and player:getMark("tj040__fengmin_draw-turn") == 0 then
      for _, move in ipairs(data) do
        if move.from then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip and move.from:hasEmptyEquipSlot() then
              event:setCostData(self, { from = move.from })
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = event:getCostData(self).from
    if room.logic:getCurrentEvent():findParent(GameEvent.Turn, true) then
      room:setPlayerMark(player, "tj040__fengmin_draw-turn", 1)
    end
    local n = 0
    for _, sub_type in ipairs({ 3, 4, 5, 6, 7 }) do
      n = n + #from:getAvailableEquipSlots(sub_type) - #from:getEquipments(sub_type)
    end
    if n > 0 then
      player:drawCards(n, fengmin.name)
    end
  end,
})

return fengmin
