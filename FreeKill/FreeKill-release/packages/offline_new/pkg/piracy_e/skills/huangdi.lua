
local huangdi = fk.CreateSkill {
  name = "huangdi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["huangdi"] = "皇帝",
  [":huangdi"] = "锁定技，每轮开始时和结束时，你获得所有其他角色的手牌（不计入手牌上限），"..
  "然后所有其他角色依次选择一项：1.减1点体力上限并摸两张牌；2.回复1点体力。",

  ["huangdi_draw"] = "减1点体力上限并摸两张牌",
}

local spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huangdi.name)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not player.dead then
        room:moveCardTo(p:getCardIds("h"), Card.PlayerHand, player, fk.ReasonPrey, huangdi.name, nil, false, player, "huangdi-inhand")
      end
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        local choice = room:askToChoice(p, {
          choices = { "huangdi_draw", "recover" },
          skill_name = huangdi.name,
        })
        if choice == "huangdi_draw" then
          room:changeMaxHp(p, -1)
          if not p.dead then
            p:drawCards(2, huangdi.name)
          end
        else
          room:recover {
            who = p,
            num = 1,
            recoverBy = p,
            skillName = huangdi.name,
          }
        end
      end
    end
  end,
}
huangdi:addEffect(fk.RoundStart, spec)
huangdi:addEffect(fk.RoundEnd, spec)

huangdi:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("huangdi-inhand") > 0
  end,
})

return huangdi
