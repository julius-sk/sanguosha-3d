local shengcai = fk.CreateSkill{
  name = "mhsj__shengcai",
}

Fk:loadTranslationTable {
  ["mhsj__shengcai"] = "圣裁",
  [":mhsj__shengcai"] = "出牌阶段，你可以消耗任意点魔力，将等量张手牌当无次数距离限制的【杀】使用，以此法使用的【杀】造成伤害+X"..
  "（X为你本次消耗的魔力）。",

  ["#mhsj__shengcai"] = "圣裁：消耗至多%arg点魔力，将等量手牌当【杀】使用，增加等量伤害",
}

local U = require "packages.offline_new.ofl_util"

shengcai:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = function (self, player, selected_cards, selected)
    return "#mhsj__shengcai:::"..player:getMark("@!mhsj_energy")
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = math.huge,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards < 1 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = shengcai.name
    c:addSubcards(cards)
    return c
  end,
  before_use = function(self, player, use)
    use.additionalDamage = (use.additionalDamage or 0) + #use.card.subcards
    use.extraUse = true
    U.costEnergy(player, #use.card.subcards, "mhsj")
  end,
  enabled_at_response = Util.FalseFunc,
})

shengcai:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return card and table.contains(card.skillNames, shengcai.name)
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, shengcai.name)
  end,
})

return shengcai
