local jietian = fk.CreateSkill{
  name = "mrss__jietian",
}

Fk:loadTranslationTable{
  ["mrss__jietian"] = "截天",
  [":mrss__jietian"] = "其他角色的准备阶段，你可以摸两张牌，然后其需对你使用一张牌，否则你可以对其使用一张牌，"..
  "若你造成伤害，其本回合出牌阶段不能使用牌。",

  ["#mrss__jietian-invoke"] = "截天：摸两张牌，%dest 需对你使用一张牌，否则你可以对其使用一张牌，且造成伤害后令其出牌阶段不能使用牌",
  ["#mrss__jietian-use"] = "截天：对 %src 使用一张牌，否则其可以对你使用一张牌",
  ["#mrss__jietian2-use"] = "截天：对 %dest 使用一张牌，若造成伤害，其出牌阶段不能使用牌",
  ["@@mrss__jietian-turn"] = "截天",
}

jietian:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jietian.name) and target ~= player and target.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jietian.name,
      prompt = "#mrss__jietian-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, jietian.name)
    if player.dead or target.dead then return end
    local use = room:askToPlayCard(target, {
      skill_name = jietian.name,
      prompt = "#mrss__jietian-use:"..player.id,
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
        exclusive_targets = { player.id },
      },
    })
    if use or player.dead or target.dead then return end
    use = room:askToPlayCard(player, {
      skill_name = jietian.name,
      prompt = "#mrss__jietian2-use::"..target.id,
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
        exclusive_targets = { target.id },
      },
    })
    if use and use.damageDealt and not target.dead then
      room:setPlayerMark(target, "@@mrss__jietian-turn", 1)
    end
  end,
})

jietian:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return player:getMark("@@mrss__jietian-turn") > 0 and card and player.phase == Player.Play
  end,
})

return jietian
