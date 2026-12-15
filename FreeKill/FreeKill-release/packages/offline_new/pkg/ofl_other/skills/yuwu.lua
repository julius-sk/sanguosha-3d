
local yuwu = fk.CreateSkill {
  name = "yuwu",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["yuwu"] = "驭武",
  [":yuwu"] = "<a href='ctzy__confront'>对弈技</a>，出牌阶段限一次，你可以观看对手的手牌，若其中有伤害牌，你可以选择其中一张并令其使用此牌。",

  ["#yuwu"] = "驭武：观看对手的手牌，你可以令其使用其中一张伤害牌",
  ["#yuwu-ask"] = "驭武：你可以选择一张伤害牌令 %dest 使用",
  ["#yuwu-use"] = "驭武：请使用此牌",
}

yuwu:addEffect("active", {
  anim_type = "control",
  prompt = "#yuwu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(yuwu.name, Player.HistoryPhase) == 0 and
      #Fk:currentRoom().alive_players == 2 and not player:getNextAlive():isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = table.filter(target:getCardIds("h"), function (id)
      return Fk:getCardById(id).is_damage_card
    end)
    local card = room:askToChooseCards(player, {
      min = 0,
      max = 1,
      target = target,
      flag = { card_data = { { target:toLogString(), target:getCardIds("h")} } },
      skill_name = yuwu.name,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#yuwu-ask::"..target.id,
    })
    if #card > 0 then
      room:askToUseRealCard(target, {
        pattern = card,
        skill_name = yuwu.name,
        prompt = "#yuwu-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
        cancelable = false,
      })
    end
  end,
})

return yuwu
