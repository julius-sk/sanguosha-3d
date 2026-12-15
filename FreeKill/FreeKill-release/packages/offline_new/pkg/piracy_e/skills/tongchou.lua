local tongchou = fk.CreateSkill{
  name = "ofl__tongchou",
}
Fk:loadTranslationTable{
  ["ofl__tongchou"] = "统筹",
  [":ofl__tongchou"] = "出牌阶段限一次，你可以进行一次判定，若为红色，你回复1点体力；若为黑色，你本回合使用【杀】无次数限制。"..
  "然后你可以变更一次副将（每局游戏限一次）。",

  ["#ofl__tongchou"] = "统筹：进行判定，然后可以变更一次副将",
  ["@@ofl__tongchou-turn"] = "统筹",
  ["#ofl__tongchou-change"] = "统筹：是否变更副将？",
}

tongchou:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ofl__tongchou",
  can_use = function (self, player)
    return player:usedSkillTimes(tongchou.name, Player.HistoryPhase) == 0
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function (self, room, effect)
    local player = effect.from
    local judge = {
      who = player,
      reason = tongchou.name,
      pattern = ".|.|^nocolor",
    }
    room:judge(judge)
    if player.dead then return end
    if judge.card.color == Card.Red then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tongchou.name,
      }
    elseif judge.card.color == Card.Black then
      room:setPlayerMark(player, "@@ofl__tongchou-turn", 1)
    end
    if player.dead or player:getMark("ofl__tongchou-noclear") > 0 then return end
    if room:askToSkillInvoke(player, {
      skill_name = tongchou.name,
      prompt = "#ofl__tongchou-change",
    }) then
      room:setPlayerMark(player, "ofl__tongchou-noclear", 1)
      local generals = room:getNGenerals(room:getSettings("generalNum"))
      local general = room:askToChooseGeneral(player, { ---@type string
        generals = generals,
        n = 1,
        no_convert = true,
      })
      table.removeOne(generals, general)
      if player.deputyGeneral ~= "" then
        table.insert(generals, player.deputyGeneral)
      end
      room:returnToGeneralPile(generals)
      room:changeHero(player, general, false, true, true, false, false)
    end
  end
})

tongchou:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("@@ofl__tongchou-turn") > 0 and card and card.trueName == "slash"
  end,
})

return tongchou
