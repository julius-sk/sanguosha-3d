
local zhaoshou = fk.CreateSkill{
  name = "mini__zhaoshou",
}

Fk:loadTranslationTable{
  ["mini__zhaoshou"] = "诏授",
  [":mini__zhaoshou"] = "出牌阶段限一次，你可以交给一名其他角色任意张牌，然后其可以使用每种类别的手牌各一张。"..
  "若其以此法使用的牌均造成了伤害或均未造成伤害，你摸其使用牌数的牌。",

  ["#mini__zhaoshou"] = "诏授：将任意张牌交给一名角色，其可以使用牌并令你摸牌",
  ["#mini__zhaoshou-use"] = "诏授：使用每种类别的手牌各一张，若均造成伤害或均未造成伤害则 %src 摸牌",

  ["$mini__zhaoshou1"] = "",
  ["$mini__zhaoshou2"] = "",
}

zhaoshou:addEffect("active", {
  anim_type = "support",
  min_card_num = 1,
  target_num = 1,
  prompt = "#mini__zhaoshou",
  can_use = function (self, player)
    return player:usedSkillTimes(zhaoshou.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.TrueFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, zhaoshou.name, nil, false, player)
    if target.dead or target:isKongcheng() then return end
    local types, results = {}, {}
    while not target.dead and not target:isKongcheng() do
      local cards = table.filter(target:getCardIds("h"), function (id)
        return not table.contains(types, Fk:getCardById(id).type)
      end)
      local use = room:askToUseRealCard(target, {
        pattern = cards,
        skill_name = zhaoshou.name,
        prompt = "#mini__zhaoshou-use:"..player.id,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
        cancelable = true,
      })
      if use then
        table.insert(types, use.card.type)
        if use.damageDealt then
          table.insert(results, 1)
        else
          table.insert(results, 0)
        end
      else
        break
      end
    end
    if not player.dead and #types > 0 and
      table.every(results, function (s)
        return s == results[1]
      end) then
      player:drawCards(#results, zhaoshou.name)
    end
  end,
})

return zhaoshou
