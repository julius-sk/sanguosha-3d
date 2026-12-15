local luanji = fk.CreateSkill{
  name = "mini_ex__luanji",
}

Fk:loadTranslationTable{
  ["mini_ex__luanji"] = "乱击",
  [":mini_ex__luanji"] = "出牌阶段，你可以将两张手牌当【万箭齐发】使用（不能使用本阶段发动此技能已使用过的花色）；"..
  "其他角色响应你使用的【万箭齐发】打出【闪】时，你与其各摸一张牌。",

  ["#mini_ex__luanji"] = "乱击：将两张手牌当【万箭齐发】使用，不能使用本阶段已用过的花色",
  ["@mini_ex__luanji-phase"] = "乱击",

  ["$mini_ex__luanji1"] = "万箭穿心，灭其士气。",
  ["$mini_ex__luanji2"] = "卿当与本公同心戮力，共安社稷。",
}

luanji:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#mini_ex__luanji",
  filter_pattern = function (self, player, card_name, selected)
    local suits = {"spade", "heart", "club", "diamond"}
    for _, v in ipairs(player:getTableMark("@mini_ex__luanji-phase")) do
      table.removeOne(suits, string.sub(v, 5))
    end
    if #suits > 0 then
      return {
        min_num = 2,
        max_num = 2,
        pattern = ".|.|".. table.concat(suits, ",") .. "|^equip",
      }
    end
  end,
  handly_pile = true,
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local card = Fk:cloneCard("archery_attack")
    card:addSubcards(cards)
    return card
  end,
  before_use = function (self, player, use)
    local mark = player:getTableMark("@mini_ex__luanji-phase")
    for _, id in ipairs(use.card.subcards) do
      table.insertIfNeed(mark, Fk:getCardById(id):getSuitString(true))
    end
    player.room:setPlayerMark(player, "@mini_ex__luanji-phase", mark)
  end,
})

luanji:addEffect(fk.CardResponding, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(luanji.name) and data.card.name == "jink" and
      data.responseToEvent and data.responseToEvent.from == player and
      data.responseToEvent.card.trueName == "archery_attack"
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, luanji.name)
    if not target.dead then
      target:drawCards(1, luanji.name)
    end
  end,
})

return luanji
