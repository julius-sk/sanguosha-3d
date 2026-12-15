
local chongjian = fk.CreateSkill {
  name = "wzzz__chongjian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__chongjian"] = "冲坚",
  [":wzzz__chongjian"] = "限定技，出牌阶段，你可以减1点体力上限，将一张装备牌当【酒】或无视防具的任意一种【杀】使用。",

  ["#wzzz__chongjian"] = "冲坚：减1点体力上限，将一张装备牌当【酒】或无视防具的【杀】使用",

  ["$wzzz__chongjian1"] = "尔等良将，于我不堪一击！",
  ["$wzzz__chongjian2"] = "此等残兵，破之何其易也！",
}

chongjian:addEffect("viewas", {
  prompt = "#wzzz__chongjian",
  pattern = "slash,analeptic",
  interaction_helper = function(self, player)
    local all_names = table.filter(Fk:getAllCardNames("b"), function (name)
      return Fk:cloneCard(name).trueName == "slash" or name == "analeptic"
    end)
    local names = player:getViewAsCardNames(chongjian.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = chongjian.name
    return card
  end,
  before_use = function(self, player, use)
    if use.card.trueName == "slash" then
      use.extra_data = use.extra_data or {}
      use.extra_data.wzzz__chongjian = player
    end
    player.room:changeMaxHp(player, -1)
  end,
  enabled_at_play = function (self, player)
    return player:usedSkillTimes(chongjian.name, Player.HistoryGame) == 0
  end,
  enabled_at_response = Util.FalseFunc,
})

chongjian:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return (data.extra_data or {}).wzzz__chongjian == player and not data.to.dead
  end,
  on_refresh = function (self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

return chongjian
