
local chengye = fk.CreateSkill {
  name = "ty__chengye",
  tags = { Skill.Wake },
  related_skills = { "danwei" },
}

Fk:loadTranslationTable{
  ["ty__chengye"] = "承业",
  [":ty__chengye"] = "觉醒技，每个回合结束时，若你装备区的牌数不是场上唯一最多且你已受伤，你加1点体力上限并回复1点体力，"..
  "然后从牌堆或弃牌堆随机使用装备牌至你装备区的牌数为场上最多，然后你获得〖胆卫〗。",

  ["$ty__chengye1"] = "",
  ["$ty__chengye2"] = "",
}

chengye:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chengye.name) and
      player:usedSkillTimes(chengye.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:isWounded() and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return #p:getCardIds("e") > #player:getCardIds("e")
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = chengye.name,
    }
    if player.dead then return end
    while not player.dead do
      local cards = table.filter(table.connect(room.draw_pile, room.discard_pile), function (id)
        local card = Fk:getCardById(id)
        return card.type == Card.TypeEquip and player:hasEmptyEquipSlot(card.sub_type) and player:canUseTo(card, player)
      end)
      if #cards > 0 then
        local card = room:tableRandomPick(cards)
        room:useCard{
          from = player,
          tos = { player },
          card = Fk:getCardById(card),
        }
        if table.every(room:getAlivePlayers(false), function (p)
          return #p:getCardIds("e") <= #player:getCardIds("e")
        end) then
          break
        end
      else
        break
      end
    end
    room:handleAddLoseSkills(player, "ty__chengye")
  end,
})

return chengye
