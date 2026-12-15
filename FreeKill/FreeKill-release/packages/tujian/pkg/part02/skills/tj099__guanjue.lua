-- General: 界关羽 (tj099__jieguanyu) / Skill: 冠绝 (tj099__guanjue)
-- adapted from jsrg/pkg/continue/skills/guanjue.lua (FreeKill community package, GPL-3.0)
local tj099__guanjue = fk.CreateSkill{
  name = "tj099__guanjue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj099__guanjue"] = "冠绝",
  [":tj099__guanjue"] = "锁定技，当你使用或打出一张牌时，你令所有其他角色于此回合内不能使用或打出花色与之相同的牌。",

  ["@[suits]tj099__guanjue-turn"] = "冠绝",

}

tj099__guanjue:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj099__guanjue.name) and
      data.card.suit ~= Card.NoSuit and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not table.contains(p:getTableMark("@[suits]tj099__guanjue-turn"), data.card.suit)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      room:doIndicate(player, {p})
      room:addTableMarkIfNeed(p, "@[suits]tj099__guanjue-turn", data.card.suit)
    end
  end,
})

tj099__guanjue:addEffect(fk.CardResponding, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj099__guanjue.name) and
      data.card.suit ~= Card.NoSuit and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not table.contains(p:getTableMark("@[suits]tj099__guanjue-turn"), data.card.suit)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      room:doIndicate(player, {p})
      room:addTableMarkIfNeed(p, "@[suits]tj099__guanjue-turn", data.card.suit)
    end
  end,
})

tj099__guanjue:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("@[suits]tj099__guanjue-turn"), card.suit)
  end,
  prohibit_response = function(self, player, card)
    return card and table.contains(player:getTableMark("@[suits]tj099__guanjue-turn"), card.suit)
  end,
})

return tj099__guanjue
