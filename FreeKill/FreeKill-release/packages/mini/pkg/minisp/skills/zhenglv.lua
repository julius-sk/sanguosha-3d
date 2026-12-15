
local zhenglv = fk.CreateSkill {
  name = "zhenglv",
  max_branches_use_time = {
    ["discard"] = {
      [Player.HistoryPhase] = 1
    },
    ["draw"] = {
      [Player.HistoryPhase] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["zhenglv"] = "正律",
  [":zhenglv"] = "出牌阶段各限一次，1.你可以令一名手牌数大于你的角色弃置一张牌，然后若你与其手牌数相同，你视为使用一张【无中生有】；"..
  "2.你可以令一名手牌数小于你的角色摸一张牌，然后若你与其手牌数相同，你视为使用一张【酒】。",

  ["#zhenglv"] = "正律：令一名手牌数大于/小于你的角色弃/摸一张牌，然后若你与其手牌数相同，你视为使用【无中生有】/【酒】",

  ["$zhenglv1"] = "",
  ["$zhenglv2"] = "",
}

zhenglv:addEffect("active", {
  anim_type = "control",
  prompt = "#zhenglv",
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    if #selected == 0 and to_select ~= player then
      if zhenglv:withinBranchTimesLimit(player, "discard", Player.HistoryPhase) then
        if to_select:getHandcardNum() > player:getHandcardNum() then
          return true
        end
      end
      if zhenglv:withinBranchTimesLimit(player, "draw", Player.HistoryPhase) then
        if to_select:getHandcardNum() < player:getHandcardNum() then
          return true
        end
      end
    end
  end,
  on_cost = function(self, player, data, extra_data)
    return { history_branch = data.tos[1]:getHandcardNum() > player:getHandcardNum() and "discard" or "draw" }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if target:getHandcardNum() > player:getHandcardNum() then
      room:askToDiscard(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = zhenglv.name,
        cancelable = false,
      })
      if target:getHandcardNum() == player:getHandcardNum() and not player.dead then
        room:useVirtualCard("ex_nihilo", nil, player, player, zhenglv.name)
      end
    else
      target:drawCards(1, zhenglv.name)
      if target:getHandcardNum() == player:getHandcardNum() and not player.dead then
        room:useVirtualCard("analeptic", nil, player, player, zhenglv.name)
      end
    end
  end,
}, { check_skill_limit = true })

return zhenglv
