local wd__fenjie = fk.CreateSkill {
  name = "wd__fenjie"
}

Fk:loadTranslationTable{
  ['wd__fenjie'] = '分界',
  ['#wd__fenjie-invoke'] = '分界：你可以减1点体力上限，修改〖搏虎〗！',
  [':wd__fenjie'] = '限定技，回合开始时，你可以减1点体力上限，然后修改〖搏虎〗：<br>将“选择一项”改为“选择两项”；<br>增加选项“3.弃牌阶段开始时，你令一至两名其他角色各将X张手牌交给你，然后你分别将等量的牌交给这些角色”。',
}

wd__fenjie:addEffect(fk.EventPhaseChanging, {
  frequency = Skill.Limited,
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__fenjie.name) and data.from == Player.RoundStart and
      player:usedSkillTimes(wd__fenjie.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wd__fenjie.name,
      prompt = "#wd__fenjie-invoke"
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeMaxHp(player, -1)
    player.room:setPlayerMark(player, "wd__bohu_updata", 1)
  end,
})

return wd__fenjie
