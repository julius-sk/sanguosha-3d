local caishi = fk.CreateSkill {
  name = "ofl__caishi",
}

Fk:loadTranslationTable{
  ["ofl__caishi"] = "才识",
  [":ofl__caishi"] = "摸牌阶段开始时，你可以选择一项：1.少摸一张牌，本回合〖忠鉴〗你可以多展示自己一张手牌；2.本回合手牌上限-1，"..
  "本回合〖忠鉴〗你可以多展示目标角色一张手牌；3.多摸两张牌，本回合不能发动〖忠鉴〗。",

  ["ofl__caishi_1"] = "少摸一张牌，本回合“忠鉴”可以多展示自己一张手牌",
  ["ofl__caishi_2"] = "本回合手牌上限-1，本回合“忠鉴”可以多展示目标一张手牌",
  ["ofl__caishi_3"] = "多摸两张牌，本回合不能发动“忠鉴”",
  ["@@ofl__caishi_1-turn"] = "忠鉴多展示",
  ["@@ofl__caishi_2-turn"] = "忠鉴展示对方",
  ["@@ofl__caishi_3-turn"] = "禁用忠鉴",

  ["$ofl__caishi1"] = "清识难尚，至德可师。",
  ["$ofl__caishi2"] = "知书达礼，博古通今。",
}

caishi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(caishi.name) and player.phase == Player.Draw
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "ofl__caishi_1", "ofl__caishi_2", "ofl__caishi_3", "Cancel" },
      skill_name = caishi.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:setPlayerMark(player, "@@"..choice.."-turn", 1)
    if choice == "ofl__caishi_1" then
      room:setPlayerMark(player, "ofl__caishi_1-phase", 1)
    elseif choice == "ofl__caishi_2" then
      room:addPlayerMark(player, MarkEnum.MinusMaxCardsInTurn, 1)
    elseif choice == "ofl__caishi_3" then
      room:setPlayerMark(player, "ofl__caishi_3-phase", 1)
    end
  end,
})

caishi:addEffect(fk.DrawNCards, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:usedSkillTimes(caishi.name, Player.HistoryPhase) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.n = data.n - player:getMark("ofl__caishi_1-phase") + 2 * player:getMark("ofl__caishi_3-phase")
  end,
})

return caishi
