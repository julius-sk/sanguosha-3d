local wd__zhucheng = fk.CreateSkill {
  name = "wd__zhucheng"
}

Fk:loadTranslationTable{
  ['wd__zhucheng'] = '筑城',
  ['liufu_zhu'] = '筑',
  ['#wd__zhucheng-invoke'] = '筑城：你可以将牌堆顶%arg张牌作为“筑”置于武将牌上',
  ['#wd__zhucheng-get'] = '筑城：你可以获得所有“筑”',
  ['#wd__zhucheng_trigger'] = '筑城',
  ['#wd__zhucheng-discard'] = '筑城：你需弃置%arg张牌，否则此【杀】对 %src 无效',
  [':wd__zhucheng'] = '①结束阶段，若没有“筑”，你可以将牌堆顶X张牌置于你的武将牌上（X为你已损失体力值且至少为1），称为“筑”，否则你可以获得所有“筑”。<br>②锁定技，当你成为【杀】的目标时，使用者需弃置“筑”的数量张牌，否则此【杀】对你无效。',
}

wd__zhucheng:addEffect(fk.EventPhaseStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player)
    return target == player and player:hasSkill(wd__zhucheng.name) and player.phase == Player.Finish
  end,
  on_cost = function(self, event, target, player)
    local prompt
    if #player:getPile("liufu_zhu") == 0 then
      prompt = "#wd__zhucheng-invoke:::"..math.max(player:getLostHp(), 1)
    else
      prompt = "#wd__zhucheng-get"
    end
    return player.room:askToSkillInvoke(player, {
      skill_name = wd__zhucheng.name,
      prompt = prompt
    })
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    if #player:getPile("liufu_zhu") == 0 then
      local dummy = Fk:cloneCard("dilu")
      dummy:addSubcards(room:getNCards(math.max(player:getLostHp(), 1)))
      player:addToPile("liufu_zhu", dummy, true, wd__zhucheng.name)
    else
      local dummy = Fk:cloneCard("dilu")
      dummy:addSubcards(player:getPile("liufu_zhu"))
      room:obtainCard(player, dummy, false, fk.ReasonJustMove)
    end
  end,
})

wd__zhucheng:addEffect(fk.TargetConfirmed, {
  name = "#wd__zhucheng_trigger",
  anim_type = "defensive",
  frequency = Skill.Compulsory,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__zhucheng.name) and (data.card.trueName == "slash") and
      data.from ~= player.id and #player:getPile("liufu_zhu") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = room:getPlayerById(data.from)
    local n = #player:getPile("liufu_zhu")
    if from.dead or #from:getCardIds("he") < n or
      #room:askToDiscard(from, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = wd__zhucheng.name,
        cancelable = true,
        pattern = ".",
        prompt = "#wd__zhucheng-discard:"..player.id.."::"..n
      }) < n then
      table.insertIfNeed(data.nullifiedTargets, player.id)
    end
  end,
})

return wd__zhucheng
