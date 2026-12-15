
local shengfu = fk.CreateSkill {
  name = "shengfu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["shengfu"] = "绳缚",
  [":shengfu"] = "锁定技，你的回合结束时，弃置一张场上其他角色的坐骑牌。",

  ["#shengfu-choose"] = "绳缚：弃置一名其他角色的一张坐骑牌",

  ["$shengfu"] = "想跑？痴人说梦！",
}

shengfu:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shengfu.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return table.find(p:getEquipCards(), function(card)
          return card.sub_type == Card.SubtypeDefensiveRide or card.sub_type == Card.SubtypeOffensiveRide
        end) ~= nil
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return table.find(p:getEquipCards(), function(card)
        return card.sub_type == Card.SubtypeDefensiveRide or card.sub_type == Card.SubtypeOffensiveRide
      end) ~= nil
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#shengfu-choose",
      skill_name = shengfu.name,
      cancelable = false,
    })[1]
    local cards = {}
    for _, card in ipairs(to:getEquipCards()) do
      if card.sub_type == Card.SubtypeDefensiveRide or card.sub_type == Card.SubtypeOffensiveRide then
        table.insertIfNeed(cards, card:getEffectiveId())
      end
    end
    local id = room:askToChooseCard(player, {
      target = to,
      flag = { card_data = { { "equip_horse", cards } } },
      skill_name = shengfu.name,
    })
    room:throwCard(id, shengfu.name, to, player)
  end,
})

return shengfu
