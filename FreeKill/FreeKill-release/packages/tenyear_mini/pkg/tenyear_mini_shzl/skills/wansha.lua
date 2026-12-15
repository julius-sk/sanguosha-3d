
local wansha = fk.CreateSkill {
  name = "ty_m__wansha",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ty_m__wansha"] = "完杀",
  [":ty_m__wansha"] = "锁定技，不处于濒死状态的其他角色于你的回合内不能使用【桃】；任意角色的濒死结算中，除你和濒死角色外的其他角色非锁定技失效。",

  ["$ty_m__wansha1"] = "",
  ["$ty_m__wansha2"] = "",
}

wansha:addEffect("prohibit" ,{
  prohibit_use = function(self, player, card)
    if card.name == "peach" and not player.dying then
      local current = Fk:currentRoom():getCurrent()
      return current and current:hasSkill(wansha.name) and current ~= player
    end
  end,
})

wansha:addEffect("invalidity", {
  recheck_invalidity = true,
  invalidity_func = function(self, from, skill)
    if table.find(Fk:currentRoom().players, function(p)
      return p.dying
    end) and
    table.find(Fk:currentRoom().alive_players, function(p)
      return p:hasSkill(wansha.name) and p ~= from
    end) and
    not from.dying then
      return table.contains(from.player_skills, skill) and skill:isPlayerSkill(from) and
        not skill:hasTag(Skill.Compulsory)
    end
  end,
})

wansha:addEffect(fk.EnterDying, {
  anim_type = "offensive",
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(wansha.name)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local targets = room:getAlivePlayers()
    table.removeOne(targets, player)
    table.removeOne(targets, target)
    room:notifySkillInvoked(player, wansha.name, "offensive", targets)
    player:broadcastSkillInvoke(wansha.name)
  end,
})

return wansha
