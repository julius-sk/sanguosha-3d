
local jiushi = fk.CreateSkill {
  name = "ofl_evil__jiushi",
}

Fk:loadTranslationTable{
  ["ofl_evil__jiushi"] = "酒诗",
  [":ofl_evil__jiushi"] = "你可以将武将牌翻至背面并视为使用一张【酒】。",
}

jiushi:addEffect("viewas", {
  anim_type = "support",
  prompt = "#jiushi",
  pattern = "analeptic",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  before_use = function(self, player)
    player:turnOver()
  end,
  view_as = function(self, player)
    local c = Fk:cloneCard("analeptic")
    c.skillName = jiushi.name
    return c
  end,
  enabled_at_play = function (self, player)
    return player.faceup
  end,
  enabled_at_response = function (self, player, response)
    return player.faceup and not response
  end,
})

local AI = Fk.Ltk.AI
jiushi:addAI(AI.reuse("jiushi", AI.ActiveStrategy))

return jiushi
