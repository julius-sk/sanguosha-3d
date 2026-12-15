
local niepan = fk.CreateSkill({
  name = "mou__niepan",
  tags = { Skill.Limited },
})

Fk:loadTranslationTable{
  ["mou__niepan"] = "涅槃",
  [":mou__niepan"] = "限定技，出牌阶段或当你进入濒死状态时，你可以弃置区域中所有牌，摸三张牌，将体力值回复至3，并复原武将牌。"..
  "此后，当你造成火焰伤害后，你摸一张牌。",

  ["$mou__niepan1"] = "凤雏涅槃，只为再生！",
  ["$mou__niepan2"] = "烈火焚身，凤羽更丰！",
}

niepan:addEffect("active", {
  anim_type = "defensive",
  prompt = "#m_ex__niepan",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(niepan.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    player:throwAllCards("hej", niepan.name)
    if player.dead then return end
    player:drawCards(3, niepan.name)
    if player.dead then return end
    if player.hp < 3 then
      room:recover{
        who = player,
        num = 3 - player.hp,
        recoverBy = player,
        skillName = niepan.name,
      }
      if player.dead then return end
    end
    player:reset()
  end,
})

niepan:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(niepan.name) and
      player.dying and player.hp < 1 and
      player:usedSkillTimes(niepan.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(niepan.name)
    room:notifySkillInvoked(player, niepan.name, "defensive")
    Fk.skills[niepan.name]:onUse(room, {
      from = player,
    })
  end,
})

niepan:addEffect(fk.Damage, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(niepan.name) and
      player:usedSkillTimes(niepan.name, Player.HistoryGame) > 0 and
      data.damageType == fk.FireDamage
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:broadcastSkillInvoke(niepan.name)
    player.room:notifySkillInvoked(player, self.name, "drawcard")
    player:drawCards(1, niepan.name)
  end,
})

return niepan
