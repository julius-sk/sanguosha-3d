
local juemie = fk.CreateSkill{
  name = "os__juemie",
}

Fk:loadTranslationTable{
  ["os__juemie"] = "绝灭",
  [":os__juemie"] = "出牌阶段限一次，你可以将三十六张“人方”置入弃牌堆，若如此做，"..
  "则<a href='os__shifa_href'>施法</a>：你对X名角色造成36点雷电伤害。",

  ["#os__juemie"] = "绝灭：将三十六张“人方”置入弃牌堆，施法以造成36点雷电伤害！",
  ["#os__juemie-conjure"] = "绝灭：施法，第X个回合结束对等量角色造成36点雷电伤害！",
  ["@os__juemie"] = "绝灭",
  ["#os__juemie-choose"] = "绝灭：对%arg名角色造成36点雷电伤害！",
}

juemie:addEffect("active", {
  anim_type = "offensive",
  prompt = "#os__juemie",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return #player:getPile("os__renfang") >= 36 and player:usedSkillTimes(juemie.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = table.slice(player:getPile("os__renfang"), 1, 37)
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, juemie.name, nil, true, player)
    if player.dead then return end
    local num = room:askToChoice(player, {
      choices = { "1", "2", "3" },
      skill_name = juemie.name,
      prompt = "#os__juemie-conjure",
    })
    room:setPlayerMark(player, "@os__juemie", num .. "-" .. num)
  end,
})

juemie:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player)
    return player:getMark("@os__juemie") ~= 0 and string.sub(player:getMark("@os__juemie"), -1) == "0"
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    local nums = string.split(player:getMark("@os__juemie"), "-")
    local num = tonumber(nums[1])  ---@cast num integer
    room:setPlayerMark(player, "@os__juemie", 0)
    local tos = room:askToChoosePlayers(player, {
      min_num = num,
      max_num = num,
      targets = room.alive_players,
      skill_name = juemie.name,
      prompt = "#os__juemie-choose:::"..num,
      cancelable = false,
    })
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 36,
          damageType = fk.ThunderDamage,
          skillName = juemie.name,
        }
      end
    end
  end,

  can_refresh = function(self, event, target, player)
    return player:getMark("@os__juemie") ~= 0
  end,
  on_refresh = function(self, event, target, player)
    local room = player.room
    local nums = string.split(player:getMark("@os__juemie"), "-")
    local num = tonumber(nums[1])
    local num2 = (tonumber(nums[2]) or 1) - 1
    room:setPlayerMark(player, "@os__juemie", num .. "-" .. num2)
  end,
})

return juemie
