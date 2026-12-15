
local kuangxiang = fk.CreateSkill {
  name = "ofl_shi__kuangxiang",
}

Fk:loadTranslationTable{
  ["ofl_shi__kuangxiang"] = "匡襄",
  [":ofl_shi__kuangxiang"] = "出牌阶段限一次，你可以与一名手牌数不大于你的其他角色交换手牌，直到你下个出牌阶段开始，"..
  "你和其共计失去三张手牌后，你可以执行一次〖蓄业〗的效果。",

  ["$ofl_shi__kuangxiang1"] = "既受太守之任，必阻来犯之贼。",
  ["$ofl_shi__kuangxiang2"] = "为人臣者，固当挽主于危难，救民于水火。",
  ["$ofl_shi__kuangxiang3"] = "匡主益民，固吾之任也，岂可不为？",
}

kuangxiang:addEffect("active", {
  anim_type = "control",
  prompt = "#mobile__kuangxiang",
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(kuangxiang.name, Player.HistoryPhase) == 0 and
      not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and player ~= to_select and to_select:getHandcardNum() <= player:getHandcardNum()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:swapAllCards(player, { player, target }, kuangxiang.name)
    if player:hasSkill(kuangxiang.name, true) then
      local mark = player:getTableMark(kuangxiang.name)
      if mark[target] then
        mark[target] = math.min(mark[target], 3)
      else
        mark[target] = 3
      end
      room:setPlayerMark(player, kuangxiang.name, mark)
    end
  end,
})

kuangxiang:addEffect(fk.EventPhaseStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.phase == Player.Play
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, kuangxiang.name, 0)
  end,
})

kuangxiang:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, kuangxiang.name, 0)
end)

kuangxiang:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kuangxiang.name) then
      for _, move in ipairs(data) do
        if move.extra_data and (move.extra_data.ofl_shi__kuangxiang or {})[player] then
          return true
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = kuangxiang.name,
      prompt = "#mobile__kuangxiang-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    Fk.skills["ofl_shi__xuye"]:use(event, player, player, data)
  end,

  can_refresh = function (self, event, target, player, data)
    return player:getMark(kuangxiang.name) ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local mark = player:getTableMark(kuangxiang.name)
    for _, move in ipairs(data) do
      if move.from then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            if move.from == player then
              for k, _ in pairs(mark) do
                mark[k] = mark[k] - 1
                if mark[k] == 0 then
                  mark[k] = nil
                  move.extra_data = move.extra_data or {}
                  move.extra_data.ofl_shi__kuangxiang = move.extra_data.ofl_shi__kuangxiang or {}
                  move.extra_data.ofl_shi__kuangxiang[player] = true
                end
              end
            elseif mark[move.from] then
              mark[move.from] = mark[move.from] - 1
              if mark[move.from] == 0 then
                mark[move.from] = nil
                move.extra_data = move.extra_data or {}
                move.extra_data.ofl_shi__kuangxiang = move.extra_data.ofl_shi__kuangxiang or {}
                move.extra_data.ofl_shi__kuangxiang[player] = true
              end
            end
          end
        end
      end
    end
    player.room:setPlayerMark(player, kuangxiang.name, next(mark) and mark or 0)
  end,
})

return kuangxiang
