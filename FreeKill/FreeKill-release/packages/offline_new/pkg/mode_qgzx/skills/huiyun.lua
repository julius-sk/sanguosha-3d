
local huiyun = fk.CreateSkill {
  name = "ofl_qg__huiyun",
}

Fk:loadTranslationTable{
  ["ofl_qg__huiyun"] = "晦运",
  [":ofl_qg__huiyun"] = "出牌阶段限一次，你可以展示一名敌方角色的所有手牌，并弃置其中至多两张牌，"..
  "然后你可以弃置一张与该角色弃置的牌牌名相同的牌，对其造成2点伤害。",

  ["#ofl_qg__huiyun"] = "晦运：展示一名敌方的手牌并弃置其中至多两张，然后可以弃一张牌对其造成伤害",
  ["#ofl_qg__huiyun-discard"] = "晦运：弃置其中至多两张牌",
  ["#ofl_qg__huiyun-ask"] = "晦运：你可以弃置一张同牌名的牌，对 %dest 造成2点伤害",
}

huiyun:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl_qg__huiyun",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(huiyun.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:isEnemy(player) and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = target:getCardIds("h")
    target:showCards(cards)
    if player.dead or target.dead then return end
    cards = table.filter(cards, function (id)
      return table.contains(target:getCardIds("h"), id)
    end)
    if #cards == 0 then return end
    cards = room:askToChooseCards(player, {
      min = 1,
      max = 2,
      target = target,
      flag = { card_data = { { target:toLogString(), cards } } },
      skill_name = huiyun.name,
      prompt = "#ofl_qg__huiyun-discard",
    })
    local pattern = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(pattern, Fk:getCardById(id).trueName)
    end
    room:throwCard(cards, huiyun.name, target, player)
    if player:isNude() or target.dead then return end
    if #room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = huiyun.name,
      cancelable = true,
      pattern = table.concat(pattern, ","),
      prompt = "#ofl_qg__huiyun-ask::"..target.id,
    }) > 0 then
      if not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = 2,
          skillName = huiyun.name,
        }
      end
    end
  end,
})

return huiyun
