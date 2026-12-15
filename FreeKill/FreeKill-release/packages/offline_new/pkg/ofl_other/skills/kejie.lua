local kejie = fk.CreateSkill {
  name = "kejie",
}

Fk:loadTranslationTable{
  ["kejie"] = "克捷",
  [":kejie"] = "每当你摸牌阶段结束，若当前手牌数小于5，受伤角色可对你发动<a href=':xiantu'>〖献图〗</a>，" ..
  "然后你可将任意张【闪】重铸，本回合增加等量【杀】的使用次数。",

  ["#kejie-recast"] = "克捷：重铸任意张【闪】，本回合增加等量使用【杀】次数上限",
}

kejie:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kejie.name) and player.phase == Player.Draw and
      player:getHandcardNum() < 5 and
      table.find(player.room.alive_players, function(p)
        return p:isWounded()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = table.filter(player.room:getAlivePlayers(), function(p)
      return p:isWounded()
    end) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(), function(p)
      return p:isWounded()
    end)

    for _, p in ipairs(targets) do
      if p:isAlive() and player:isAlive() and
        room:askToSkillInvoke(p, {
          skill_name = "xiantu",
          prompt = "#xiantu-invoke::" .. player.id,
        }) then
        local skill = Fk.skills["xiantu"]
        if not room:hasSkill(skill) then
          room:addSkill(skill)
        end
        skill:use(nil, player, p, {})
      end
    end
    if player.dead then return end
    local ids = room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      pattern = "jink",
      skill_name = kejie.name,
      prompt = "#kejie-recast",
    })
    if #ids > 0 then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", #ids)
      room:recastCard(ids, player, kejie.name)
    end
  end,
})

return kejie
