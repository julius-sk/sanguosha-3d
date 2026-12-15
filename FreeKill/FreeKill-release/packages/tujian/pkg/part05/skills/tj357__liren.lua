-- 史阿 (tj357__shia) / 砺刃 (tj357__liren)
-- adapted from tenyear/pkg/tenyear_huicui/skills/liren.lua (FreeKill community package, GPL-3.0)

local tj357__liren = fk.CreateSkill {
  name = "tj357__liren",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj357__liren"] = "砺刃",
  [":tj357__liren"] = "锁定技，你的攻击范围始终为2。当有【杀】：造成伤害后，你获得之；被抵消后，你摸一张牌。你每回合以此法至多获得三张牌。",

}

tj357__liren:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj357__liren.name) and
      data.card and data.card.trueName == "slash" and player.room:getCardArea(data.card) == Card.Processing and
      player:getMark("tj357__liren-turn") < 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "tj357__liren-turn", #Card:getIdList(data.card))
    room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, tj357__liren.name, nil, true, player)
  end,
})

tj357__liren:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj357__liren.name) and
      data.card.trueName == "slash" and player:getMark("tj357__liren-turn") < 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "tj357__liren-turn", 1)
    player:drawCards(1, tj357__liren.name)
  end,
})

tj357__liren:addEffect("atkrange", {
  final_func = function (self, player)
    if player:hasSkill(tj357__liren.name) then
      return 2
    end
  end,
})

return tj357__liren
