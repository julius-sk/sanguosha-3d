local rongbian = fk.CreateSkill {
  name = "rongbian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["rongbian"] = "戎弁",
  [":rongbian"] = "锁定技，当你使用装备牌后，你随机获得一张女将牌，获得其一个技能直到你失去此牌。",

  ["@&rongbian"] = "戎弁",
  ["#rongbian-choice"] = "戎弁：获得其中一个技能",
}

local U = require "packages.utility.utility"

rongbian:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(rongbian.name) and
        data.card.type == Card.TypeEquip
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local general = table.filter(room.general_pile, function(name)
      return Fk.generals[name].gender == General.Female
    end)
    if #general == 0 then return end
    general = room:tableRandomPick(general)
    room:addTableMark(player, "@&rongbian", general)
    local choice = U.askToChooseSkills(player, {
      skill_name = rongbian.name,
      skills = Fk.generals[general]:getSkillNameList(player.role == "lord"),
      prompt = "#rongbian-choice",
    })
    room:addTableMark(player, "rongbian_skills", { skillName = choice[1], card = data.card.id })
    room:handleAddLoseSkills(player, choice)
  end,
})

rongbian:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(rongbian.name) and #player:getTableMark("rongbian_skills") > 0 then
      for _, move in ipairs(data) do
        if move.from == player and (move.to ~= player or move.toArea ~= Card.TypeEquip) then
          for _, info in ipairs(move.moveInfo) do
            return Fk:getCardById(info.cardId).type == Card.TypeEquip
                and table.find(player:getTableMark("rongbian_skills"), function(e)
                  return e.card == info.cardId
                end)
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local cardIds = {}
    local mark = player:getTableMark("rongbian_skills")
    local newMark = {}
    for _, move in ipairs(data) do
      if move.from == player and (move.to ~= player or move.toArea ~= Card.TypeEquip) then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId).type == Card.TypeEquip and
              table.find(player:getTableMark("rongbian_skills"), function(e)
                return e.card == info.cardId
              end) then
            table.insertIfNeed(cardIds, info.cardId)
          end
        end
      end
    end
    for _, e in ipairs(mark) do
      if table.contains(cardIds, e.card) then
        if player:hasSkill(e.skillName, true) then
          room:handleAddLoseSkills(player, "-" .. e.skillName)
        end
      else
        table.insertIfNeed(newMark, e)
      end
    end
    room:setPlayerMark(player, "rongbian_skills", newMark)
  end
})

return rongbian
