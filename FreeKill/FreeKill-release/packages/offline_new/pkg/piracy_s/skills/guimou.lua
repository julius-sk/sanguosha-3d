
local guimou = fk.CreateSkill {
  name = "ofl_evil__guimou",
}

Fk:loadTranslationTable{
  ["ofl_evil__guimou"] = "诡谋",
  [":ofl_evil__guimou"] = "准备阶段或结束阶段，你可以进行判定：若结果为黑色，你观看牌堆顶的两张牌，然后将这些牌交给一名角色。",

  ["#ofl_evil__guimou-choose"] = "诡谋：选择一名角色获得“诡谋”牌",
}

guimou:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guimou.name) and
      (player.phase == Player.Start or player.phase == Player.Finish)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = guimou.name,
      pattern = ".|.|black",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      local cards = room:getNCards(2)
      room:viewCards(player, {
        cards = cards,
        skill_name = guimou.name
      })
      local to = room:askToChoosePlayers(player, {
        skill_name = guimou.name,
        min_num = 1,
        max_num = 1,
        targets = room.alive_players,
        prompt = "#ofl_evil__guimou-choose",
        cancelable = false,
      })
      room:obtainCard(to[1], cards, true, fk.ReasonGive, player, guimou.name)
    end
  end,
})

local AI = Fk.Ltk.AI
guimou:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return guimou
