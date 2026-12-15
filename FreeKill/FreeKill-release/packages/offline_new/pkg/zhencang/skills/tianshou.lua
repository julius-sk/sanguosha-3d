
local tianshou = fk.CreateSkill {
  name = "cqym__tianshou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["cqym__tianshou"] = "天授",
  [":cqym__tianshou"] = "锁定技，回合结束时，若你本回合使用【杀】造成过伤害，你须移动你装备区内的一张武器牌并摸两张牌。",

  ["#cqym__tianshou-choose"] = "天授：请将装备区内的一张武器牌移动给一名其他角色，并摸两张牌",

  ["$cqym__tianshou1"] = "既怀远志，此武可助汝成之！",
  ["$cqym__tianshou2"] = "汝得此术，当勤为善行，勿动恶念！",
}

tianshou:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(tianshou.name) and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player and e.data.card and e.data.card.trueName == "slash"
      end, Player.HistoryTurn) > 0 then
      for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
        if table.find(player:getEquipCards(Card.SubtypeWeapon), function (card)
          return player:canMoveCardInBoardTo(p, card.id)
        end) then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return table.find(player:getEquipCards(Card.SubtypeWeapon), function (card)
          return player:canMoveCardInBoardTo(p, card.id)
        end) ~= nil
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#cqym__tianshou-choose",
      skill_name = tianshou.name,
      cancelable = false,
    })[1]
    local exclude_ids = table.filter(player:getCardIds("ej"), function (id)
      if Fk:getCardById(id).sub_type ~= Card.SubtypeWeapon then
        local equip = player:getVirtualEquip(id)
        return equip == nil or equip.sub_type ~= Card.SubtypeWeapon
      end
    end)
    room:askToMoveCardInBoard(player, {
      target_one = player,
      target_two = to,
      skill_name = tianshou.name,
      move_from = player,
      exclude_ids = exclude_ids,
    })
    if not player.dead then
      player:drawCards(2, tianshou.name)
    end
  end,
})

return tianshou
