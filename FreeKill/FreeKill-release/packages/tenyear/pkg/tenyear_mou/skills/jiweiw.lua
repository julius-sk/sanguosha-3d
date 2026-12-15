
local jiweiw = fk.CreateSkill {
  name = "jiweiw",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["jiweiw"] = "岌危",
  [":jiweiw"] = "限定技，出牌阶段，你可以摸体力上限一半的牌（向下取整）。若如此做，本轮结束时，若你本轮造成伤害值小于以此法摸牌数，"..
  "你失去X点体力（X为摸牌数减伤害值）。",

  ["#jiweiw"] = "岌危：摸%arg张牌，本轮结束时若造成伤害小于摸牌数则失去体力",
  ["@jiweiw-round"] = "岌危",

  ["$jiweiw1"] = "",
  ["$jiweiw2"] = "",
}

jiweiw:addEffect("active", {
  anim_type = "drawcard",
  prompt = function (self, player, selected_cards, selected_targets)
    return "#jiweiw:::"..(player.maxHp // 2)
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(jiweiw.name, Player.HistoryGame) == 0 and player.maxHp > 1
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = player.maxHp // 2
    player:drawCards(n, jiweiw.name)
    if not player.dead then
      room:setPlayerMark(player, "@jiweiw-round", "0/"..n)
      room:setPlayerMark(player, "jiweiw-round", { 0, n })
    end
  end,
})

jiweiw:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("jiweiw-round") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("jiweiw-round")
    mark[1] = math.floor(mark[1] + data.damage)
    room:setPlayerMark(player, "jiweiw-round", mark)
    room:setPlayerMark(player, "@jiweiw-round", mark[1].."/"..mark[2])
  end,
})

jiweiw:addEffect(fk.RoundEnd, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(jiweiw.name) and player:getMark("jiweiw-round") ~= 0 and
      player:getTableMark("jiweiw-round")[1] < player:getTableMark("jiweiw-round")[2]
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(jiweiw.name)
    room:notifySkillInvoked(player, self.name, "negative")
    local mark = player:getTableMark("jiweiw-round")
    local n = mark[2] - mark[1]
    room:setPlayerMark(player, "jiweiw-round", 0)
    room:setPlayerMark(player, "@jiweiw-round", 0)
    room:loseHp(player, n, jiweiw.name, player)
  end,
})

return jiweiw
