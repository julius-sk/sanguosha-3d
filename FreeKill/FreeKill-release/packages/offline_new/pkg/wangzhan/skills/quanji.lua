
local quanji = fk.CreateSkill {
  name = "wzzz__quanji",
  derived_piles = "zhonghui_quan",
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "wzzz__quanji_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__quanji"] = "权计",
  [":wzzz__quanji"] = "出牌阶段结束时，若你的手牌数大于你的体力值，或当你受到1点伤害后，你可以摸一张牌，"..
  "然后你将一张手牌置于武将牌上，称为“权”；你的手牌上限+X（X为“权”的数量）。",

  [":wzzz__quanji_inner"] = "当你受到1点伤害后，你可以摸一张牌，"..
  "然后你将一张手牌置于武将牌上，称为“权”；你的手牌上限+X（X为“权”的数量）。",

  ["#wzzz__quanji-ask"] = "权计：请将一张手牌置为“权”",

  ["$wzzz__quanji1"] = "精练策数，料敌制胜！",
  ["$wzzz__quanji2"] = "算无遗策，晋道克昌，皆吾之力也！",
}

local spec = {
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:drawCards(1, quanji.name)
    if not (player.dead or player:isKongcheng()) then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = quanji.name,
        cancelable = false,
        prompt = "#wzzz__quanji-ask",
      })
      player:addToPile("zhonghui_quan", card, true, quanji.name)
    end
  end,
}

quanji:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(quanji.name) and player.phase == Player.Play and
      player:getHandcardNum() > player.hp and player:getMark(quanji.name) == 0
  end,
  on_use = spec.on_use,
})

quanji:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_use = spec.on_use,
})

quanji:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(quanji.name) then
      return #player:getPile("zhonghui_quan")
    end
  end,
})

return quanji
