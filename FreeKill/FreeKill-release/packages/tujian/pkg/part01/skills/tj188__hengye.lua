-- General: tj188__moulvmeng (谋吕蒙)  Skill: tj188__hengye (横野)
-- adapted from tenyear/pkg/tenyear_mou/skills/hengye.lua (GPL-3.0)
local tj188__hengye = fk.CreateSkill {
  name = "tj188__hengye",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj188__hengye"] = "横野",
  [":tj188__hengye"] = "锁定技，你造成伤害后，你令你本局游戏以下数值+1（至多+3）：1.摸牌阶段摸牌数；2.出牌阶段使用【杀】的次数；3.攻击范围；4.手牌上限。若数值因此+3，每回合开始时你回复1点体力。当你杀死一名角色后，此技能重置。",

  ["@tj188__hengye"] = "横野",

}

tj188__hengye:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj188__hengye.name) and
      player:getMark("@tj188__hengye") < 3
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj188__hengye", 1)
  end,
})

tj188__hengye:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj188__hengye.name) and player:getMark("@tj188__hengye") == 3
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = tj188__hengye.name,
    }
  end,
})

tj188__hengye:addEffect(fk.DrawNCards, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj188__hengye") > 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + player:getMark("@tj188__hengye")
  end,
})

tj188__hengye:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card, to)
    if card and card.trueName == "slash" then
      return player:getMark("@tj188__hengye")
    end
  end,
})

tj188__hengye:addEffect("atkrange", {
  correct_func = function(self, player)
    return player:getMark("@tj188__hengye")
  end,
})

tj188__hengye:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("@tj188__hengye")
  end,
})

tj188__hengye:addEffect(fk.Deathed, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return data.killer == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj188__hengye", 0)
  end,
})

return tj188__hengye
