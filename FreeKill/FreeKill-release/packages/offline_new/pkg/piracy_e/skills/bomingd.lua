
local bomingd = fk.CreateSkill {
  name = "bomingd",
}

Fk:loadTranslationTable{
  ["bomingd"] = "薄命",
  [":bomingd"] = "当你进入濒死状态时，你可以弃置场上的一张【牵丝未央】，然后将体力回复至上限。",

  ["#bomingd-choose"] = "承命：弃置场上一张【牵丝未央】，将体力回复至上限",
}

bomingd:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bomingd.name) and player.dying and
      table.find(player.room:getAlivePlayers(false), function (p)
        return table.find(p:getEquipCards(Card.SubtypeTreasure), function (c)
          return c.name == "qiansiweiyang" and not player:prohibitDiscard(c)
        end) ~= nil
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return table.find(p:getEquipCards(Card.SubtypeTreasure), function (c)
        return c.name == "qiansiweiyang" and not player:prohibitDiscard(c)
      end) ~= nil
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = bomingd.name,
      prompt = "#bomingd-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = table.filter(to:getEquipCards(Card.SubtypeTreasure), function (c)
      return c.name == "qiansiweiyang" and not player:prohibitDiscard(c)
    end)
    if #card > 1 then
      card = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { to:toLogString(), card } } },
        skill_name = bomingd.name,
      })
    end
    room:throwCard(card, bomingd.name, to, player)
    if player:isWounded() and not player.dead then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = bomingd.name,
      }
    end
  end,
})

return bomingd
