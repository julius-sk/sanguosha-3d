local zengou = fk.CreateSkill {
  name = "sxfy__zengou",
}

Fk:loadTranslationTable{
  ["sxfy__zengou"] = "谮构",
  [":sxfy__zengou"] = "出牌阶段限一次，你可以观看一名角色的手牌并展示其中两张牌，"..
  "然后你视为使用一张与展示牌牌名均不同的基本牌（无次数限制），否则其摸一张牌。",

  ["#sxfy__zengou-active"] = "谮构：观看一名角色手牌展示其中两张，你视为使用展示牌名没有的基本牌",
  ["#sxfy__zengou-choose"] = "谮构：选择其中两张牌，视为使用其中没有的牌名的基本牌，无法使用则其摸牌",
  ["#sxfy__zengou-use"] = "谮构：请视为使用其中一张牌，或点“取消” %dest 摸一张牌",
}

zengou:addEffect("active", {
  prompt = "#sxfy__zengou-active",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zengou.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local ids = room:askToChooseCards(player, {
      min = 2,
      max = 2,
      target = target,
      flag = { card_data = { { "$Hand", target:getCardIds("h") } } },
      skill_name = zengou.name,
      prompt = "#sxfy__zengou-choose",
    })
    room:showCards(ids, target)
    if player.dead then return end
    local names = table.filter(Fk:getAllCardNames("b"), function(name)
      return table.every(ids, function(id)
        return name ~= Fk:getCardById(id).trueName
      end)
    end)
    local use = room:askToUseVirtualCard(player, {
      name = names,
      skill_name = zengou.name,
      prompt = "#sxfy__zengou-use",
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      cancelable = true,
    })
    if not use and not target.dead then
      target:drawCards(1, zengou.name)
    end
  end,
})

return zengou
