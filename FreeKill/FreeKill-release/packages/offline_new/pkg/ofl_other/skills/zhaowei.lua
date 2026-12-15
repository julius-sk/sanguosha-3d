
local zhaowei = fk.CreateSkill {
  name = "zhaowei",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["zhaowei"] = "昭威",
  [":zhaowei"] = "<a href='ctzy__confront'>对弈技</a>，当对手获得你的牌后，你可以令其本回合不能响应你使用的牌。",

  ["#zhaowei-invoke"] = "昭威：是否令 %dest 本回合不能响应你使用的牌？",
  ["@@zhaowei-turn"] = "昭威",
}

zhaowei:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhaowei.name) and
      #player.room:getAlivePlayers(false) == 2 and
      player:getNextAlive():getMark("@@zhaowei-turn") == 0 then
      for _, move in ipairs(data) do
        if move.from == player and move.to == player:getNextAlive() then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhaowei.name,
      prompt = "#zhaowei-invoke::"..player:getNextAlive().id,
    }) then
      event:setCostData(self, { tos = { player:getNextAlive() } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player:getNextAlive(), "@@zhaowei-turn", 1)
  end,
})

zhaowei:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getNextAlive():getMark("@@zhaowei-turn") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive(player:getNextAlive())
  end,
})

return zhaowei
