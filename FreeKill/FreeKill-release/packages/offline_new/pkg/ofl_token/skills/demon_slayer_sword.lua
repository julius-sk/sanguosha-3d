
local skill = fk.CreateSkill {
  name = "#demon_slayer_sword_skill",
  tags = { Skill.Compulsory },
  attached_equip = "demon_slayer_sword",
}

skill:addEffect("targetmod", {
  bypass_times = function (self, player, s, scope, card, to)
    return player:hasSkill(skill.name) and
      card and card.trueName == "slash" and
      (table.find(Card:getIdList(card), function (id)
        return Fk:getCardById(id, true).trueName ~= "slash"
      end) or #Card:getIdList(card) > 1)
  end,
})

return skill
