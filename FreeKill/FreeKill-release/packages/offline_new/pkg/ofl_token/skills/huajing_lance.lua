local skill = fk.CreateSkill {
  name = "#huajing_e_lance_skill",
  tags = { Skill.Compulsory },
  attached_equip = "huajing_e_lance",
}

local U = require "packages.offline_new.ofl_util"

skill:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card.trueName == "slash" and data.card.color == Card.Black
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards1 = table.filter(room.discard_pile, function (id)
      return Fk:getCardById(id).name == "jink"
    end)
    local cards2 = table.filter(room:getBanner("@$fhyx_extra_pile"), function(id)
      return Fk:getCardById(id).name == "jink"
    end)
    local card_data = {}
    if #cards1 > 0 then
      table.insert(card_data, { "pile_discard", cards1 })
    end
    if #cards2 > 0 then
      table.insert(card_data, { "@$fhyx_extra_pile", cards2 })
    end
    local id = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = card_data },
      skill_name = skill.name,
      prompt = "#huajing_e_lance-prey",
    })
    room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, skill.name, nil, true, player)
  end,
})

skill:addAcquireEffect(function (self, player, is_start)
  U.PrepareExtraPile(player.room)
end)

return skill
