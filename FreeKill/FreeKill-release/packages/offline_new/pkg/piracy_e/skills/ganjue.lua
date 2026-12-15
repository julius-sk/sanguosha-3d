
local ganjue = fk.CreateSkill {
  name = "ofl_shi__ganjue",
}

Fk:loadTranslationTable{
  ["ofl_shi__ganjue"] = "敢决",
  [":ofl_shi__ganjue"] = "出牌阶段限一次，你可以将装备牌当【杀】使用，然后目标角色展示其所有手牌，"..
  "你可以弃置所有与此【杀】花色相同的手牌，令此【杀】不能被响应。",

  ["#ofl_shi__ganjue"] = "敢决：将一张装备牌当【杀】使用，目标展示所有手牌",
  ["#ofl_shi__ganjue-discard"] = "敢决：是否弃置所有%arg手牌，令此【杀】不可响应？",

  ["$ofl_shi__ganjue1"] = "趁敌远来未稳，众将随我冲杀。",
  ["$ofl_shi__ganjue2"] = "可有壮士，敢与我夜袭贼军。",
}

ganjue:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#ofl_shi__ganjue",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local card = Fk:cloneCard("slash")
    card:addSubcard(cards[1])
    card.skillName = ganjue.name
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    use.extraUse = true
    for _, p in ipairs(use.tos) do
      if not p:isKongcheng() then
        p:showCards(p:getCardIds("h"))
      end
    end
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):compareSuitWith(use.card) and
        not player:prohibitDiscard(id) and not table.contains(use.card.subcards, id)
    end)
    if #cards > 0 and
      room:askToSkillInvoke(player, {
        skill_name = ganjue.name,
        prompt = "#ofl_shi__ganjue-discard:::"..use.card:getSuitString(true)
      }) then
      room:throwCard(cards, ganjue.name, player, player)
      use.disresponsiveList = table.simpleClone(room.players)
    end
  end,
  enabled_at_play = function (self, player)
    return player:usedSkillTimes(ganjue.name, Player.HistoryPhase) == 0
  end,
})

ganjue:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, ganjue.name)
  end,
})

return ganjue
