
local yinsha = fk.CreateSkill({
  name = "ofl_qg__yinsha",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__yinsha"] = "隐煞",
  [":ofl_qg__yinsha"] = "锁定技，敌方角色的出牌阶段开始时，若其手牌数大于其体力上限，你本回合不能成为【杀】的目标。",

  ["@@ofl_qg__yinsha-turn"] = "隐煞",
}

yinsha:addEffect(fk.EventPhaseStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yinsha.name) and player:isEnemy(target) and target.phase == Player.Play and
      target:getHandcardNum() > target.maxHp
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl_qg__yinsha-turn", 1)
  end,
})

yinsha:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to:getMark("@@ofl_qg__yinsha-turn") > 0 and card and card.trueName == "slash"
  end,
})

return yinsha
