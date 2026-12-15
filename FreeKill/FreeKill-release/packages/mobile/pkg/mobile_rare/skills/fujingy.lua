
local fujingy = fk.CreateSkill {
  name = "fujingy",
}

Fk:loadTranslationTable{
  ["fujingy"] = "抚境",
  [":fujingy"] = "每轮限一次，一名角色的准备阶段，你可以令其摸两张牌，然后其可以交给你任意张牌。因此手牌数等于体力上限的角色回复1点体力。",

  ["#fujingy-invoke"] = "抚境：你可以令 %dest 摸两张牌，其可以交给你任意张牌",
  ["#fujingy-give"] = "抚境：你可以交给 %dest 任意张牌，手牌数等于体力上限的角色回复1点体力",

  ["$fujingy1"] = "",
  ["$fujingy2"] = "",
}

---@param room AbstractRoom
---@param player Player
---@param friend string
---@return boolean
local function LinjiangFriend(room, player, friend)
  return (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode")) and
    table.find(room.alive_players, function (p)
      return p.role == player.role and (p.general:endsWith(friend) or p.deputyGeneral:endsWith(friend))
    end) ~= nil
end

fujingy:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fujingy.name) and target.phase == Player.Start and
      not target.dead and
      player:usedSkillTimes(fujingy.name, Player.HistoryRound) <
      (LinjiangFriend(player.room, player, "battlefield__wangjun") and 2 or 1)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = fujingy.name,
      prompt = "#fujingy-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(2, fujingy.name)
    if not player.dead and not target:isNude() and target ~= player then
      local cards = room:askToCards(target, {
        skill_name = fujingy.name,
        include_equip = true,
        min_num = 1,
        max_num = 999,
        prompt = "#fujingy-give::"..target.id,
        cancelable = false,
      })
      room:moveCardTo(cards, Player.Hand, player, fk.ReasonGive, fujingy.name, nil, false, target)
    end
    if not player.dead and player:getHandcardNum() == player.maxHp then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = fujingy.name,
      }
    end
    if not target.dead and target:getHandcardNum() == target.maxHp then
      room:recover{
        who = target,
        num = 1,
        recoverBy = target,
        skillName = fujingy.name,
      }
    end
  end,
})

return fujingy
