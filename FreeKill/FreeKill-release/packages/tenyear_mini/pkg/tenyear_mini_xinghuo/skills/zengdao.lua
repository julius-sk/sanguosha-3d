
local zengdao = fk.CreateSkill {
  name = "ty_m__zengdao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ty_m__zengdao"] = "赠刀",
  [":ty_m__zengdao"] = "限定技，出牌阶段，你可以将装备区里的任意张牌置于一名其他角色的武将牌旁，"..
  "当该角色造成伤害时，其获得一张“赠刀”牌，然后此伤害+1。",

  ["#ty_m__zengdao"] = "赠刀：将任意装备置为一名角色的“赠刀”牌，其造成伤害时获得一张“赠刀”牌使伤害+1",
  ["#ty_m__zengdao-invoke"] = "赠刀：获得一张“赠刀”牌，使你造成的伤害+1",

  ["$ty_m__zengdao1"] = "有功赏之，有过罚之。",
  ["$ty_m__zengdao2"] = "治军之道，功过分明。",
}

zengdao:addEffect("active", {
  anim_type = "support",
  prompt = "#ty_m__zengdao",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return #player:getCardIds("e") > 0 and player:usedSkillTimes(zengdao.name, Player.HistoryGame) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("e"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    effect.tos[1]:addToPile(zengdao.name, effect.cards, true, zengdao.name)
  end,
})

zengdao:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and #player:getPile(zengdao.name) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = zengdao.name,
      pattern = ".|.|.|ty_m__zengdao",
      prompt = "#ty_m__zengdao-invoke",
      expand_pile = zengdao.name,
      cancelable = false,
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, zengdao.name, nil, true, player)
    data:changeDamage(1)
  end,
})

return zengdao
