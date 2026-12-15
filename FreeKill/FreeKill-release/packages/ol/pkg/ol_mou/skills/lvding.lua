
local lvding = fk.CreateSkill {
  name = "lvding",
}

Fk:loadTranslationTable{
  ["lvding"] = "虑定",
  [":lvding"] = "出牌阶段限一次，你可以重铸任意张牌，然后使用一张牌。"..
  "若此牌目标角色的手牌数或体力值与你相同，且你此阶段失去装备区的牌数小于3，此技能视为未发动过。",

  ["#lvding"] = "虑定：重铸任意张牌，然后使用一张牌",
  ["#lvding-use"] = "虑定：请使用一张牌",
}

lvding:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#lvding",
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(lvding.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.TrueFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:recastCard(effect.cards, player, lvding.name)
    if player.dead then return end
    local use = room:askToPlayCard(player, {
      skill_name = lvding.name,
      prompt = "#lvding-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
      },
      skip = true,
    })
    if use == nil then return end
    --TODO: 次数限制待定
    if use.card.trueName ~= "analeptic" then
      use.extraUse = false
    end
    room:useCard(use)
    if player.dead then return end
    --TODO: 目标判断待定
    if #use.tos > 0 and (use.tos[1]:getHandcardNum() == player:getHandcardNum() or use.tos[1].hp == player.hp) then
      local n = 0
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerEquip then
                n = n + 1
                if n >= 3 then
                  return true
                end
              end
            end
          end
        end
      end, Player.HistoryPhase)
      if n < 3 then
        player:setSkillUseHistory(lvding.name, 0, Player.HistoryPhase)
      end
    end
  end,
})

return lvding
