local hexian = fk.CreateSkill{
  name = "hexian",
}

Fk:loadTranslationTable{
  ["hexian"] = "和弦",
  [":hexian"] = "当你回复体力后，你可以令一名其他角色回复1点体力并弃置一张装备牌。",

  ["#hexian-choose"] = "和弦：你可以令一名角色回复1点体力并弃置一张装备",

  ["$hexian"] = "悠悠琴音，人人自醉。",
}

hexian:addEffect(fk.HpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hexian.name) and
      not table.find(player.room.alive_players, function(p)
        return p.dying
      end) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = hexian.name,
      prompt = "#hexian-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:recover{
      who = to,
      num = 1,
      recoverBy = player,
      skillName = hexian.name,
    }
    if not to.dead and not to:isNude() then
      room:askToDiscard(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = hexian.name,
        cancelable = false,
        pattern = ".|.|.|.|.|equip",
      })
    end
  end,
})

hexian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:recover{
          who = p,
          num = 1,
          recoverBy = ai.player,
        }
        local cards = table.filter(p:getCardIds("he"), function (id)
          return Fk:getCardById(id).type == Card.TypeEquip and not p:prohibitDiscard(id)
        end)
        logic:throwCard(table.random(cards), self.skill_name, p, p)
      end,
    })
  end,
})

return hexian
