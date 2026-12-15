
local baijiang = fk.CreateSkill {
  name = "ofl__baijiang",
}

Fk:loadTranslationTable{
  ["ofl__baijiang"] = "拜将",
  [":ofl__baijiang"] = "游戏开始时或出牌阶段限一次，若你手牌的类型数小于三，你可以展示手牌并摸牌直到类型数为三。",

  ["#ofl__baijiang"] = "拜将：你可以展示手牌，摸牌直到手牌中有三种类别",
}

local function getCount(player)
  local types = {}
  for _, id in ipairs(player:getCardIds("h")) do
    table.insertIfNeed(types, Fk:getCardById(id).type)
  end
  return #types
end

baijiang:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ofl__baijiang",
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and getCount(player) < 3
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    player:showCards(player:getCardIds("h"))
    while not player.dead and getCount(player) < 3 do
      player:drawCards(1, baijiang.name)
    end
  end
})

baijiang:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baijiang.name) and getCount(player) < 3
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = baijiang.name,
      prompt = "#ofl__baijiang",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:showCards(player:getCardIds("h"))
    while not player.dead and getCount(player) < 3 do
      player:drawCards(1, baijiang.name)
    end
  end,
})

return baijiang
