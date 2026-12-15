
local lijian = fk.CreateSkill({
  name = "mini_mou__lijian",
  related_skills = { "wushuang" },
})

Fk:loadTranslationTable{
  ["mini_mou__lijian"] = "离间",
  [":mini_mou__lijian"] = "出牌阶段限一次，你可以选择至少两名其他角色，" ..
  "令这些角色依次对逆时针最近座次的另一名目标角色视为使用一张【决斗】。" ..
  "你可以令其中一名男性角色于结算中视为拥有〖无双〗。",

  ["#mini_mou__lijian"] = "离间：令任意名角色互相决斗！",
  ["#mini_mou__lijian-wushuang"] = "离间：你可以令其中一名男性角色于结算中视为拥有“无双”",

  ["$mini_mou__lijian1"] = "嗯哼，良宵苦短，将军可要好好珍惜。",
  ["$mini_mou__lijian2"] = "软玉在怀，大人还想要些什么？",
}

lijian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini_mou__lijian",
  can_use = function(self, player)
    return player:usedSkillTimes(lijian.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return to_select ~= player
  end,
  feasible = function (self, player, selected, selected_cards)
    return #selected > 1
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local tos = effect.tos
    local lvbu
    local males = table.filter(tos, function(to)
      return to:isMale()
    end)
    if #males > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = males,
        min_num = 1,
        max_num = 1,
        skill_name = lijian.name,
        prompt = "#mini_mou__lijian-wushuang",
        cancelable = true,
      })
      lvbu = to[1]
      if lvbu then
        if not lvbu:hasSkill("wushuang", true) then
          room:handleAddLoseSkills(lvbu, "wushuang")
        else
          lvbu = nil
        end
      end
    end
    local targets = table.simpleClone(tos)
    room:sortByAction(tos)
    for _, src in ipairs(tos) do
      if not src.dead then
        if table.contains(targets, src) then
          local dest = src
          repeat
            dest = dest:getNextAlive()
          until table.contains(tos, dest) or dest == src
          table.removeOne(targets, src)
          room:useVirtualCard("duel", nil, src, dest, lijian.name)
        else
          break
        end
      end
    end
    if lvbu then
      room:handleAddLoseSkills(lvbu, "-wushuang")
    end
  end,
})

return lijian
