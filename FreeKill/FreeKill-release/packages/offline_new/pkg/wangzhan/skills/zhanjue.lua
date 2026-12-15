
local zhanjue = fk.CreateSkill {
  name = "wzzz__zhanjue",
}

Fk:loadTranslationTable{
  ["wzzz__zhanjue"] = "战绝",
  [":wzzz__zhanjue"] = "出牌阶段限两次，你可以将所有手牌当【决斗】使用并摸一张牌，然后因此受伤的角色摸一张牌。"..
  "若你本阶段因此技能受到过伤害，此技能本阶段失效。",

  ["#wzzz__zhanjue"] = "战绝：你可以将所有手牌当【决斗】使用并摸一张牌",

  ["$wzzz__zhanjue1"] = "成败在此一举，杀！",
  ["$wzzz__zhanjue2"] = "此刻，唯有死战，安能言降！",
}

zhanjue:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#wzzz__zhanjue",
  card_filter = Util.FalseFunc,
  filter_pattern = function (self, player, card_name)
    local cards = player:getCardIds("h")
    return {
      max_num = #cards,
      min_num = #cards,
      pattern = ".|.|.|hand",
      subcards = cards
    }
  end,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("duel")
    card:addSubcards(player:getCardIds("h"))
    return card
  end,
  before_use = function (self, player, use)
    player:drawCards(1, zhanjue.name)
  end,
  after_use = function(self, player, use)
    if use.damageDealt then
      local room = player.room
      for _, p in ipairs(room:getAlivePlayers()) do
        if use.damageDealt[p] and not p.dead then
          if p == player then
            room:invalidateSkill(player, zhanjue.name, "-phase")
          end
          p:drawCards(1, zhanjue.name)
        end
      end
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(zhanjue.name, Player.HistoryPhase) < 2 and not player:isKongcheng()
  end,
})

return zhanjue
