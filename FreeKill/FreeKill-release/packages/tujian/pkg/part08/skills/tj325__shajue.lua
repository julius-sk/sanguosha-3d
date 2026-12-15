-- General: 徐荣 (tj325__xurong)
-- Skill: 杀绝 (tj325__shajue)
-- adapted from tenyear/pkg/tenyear_sp/skills/shajue.lua

local tj325__shajue = fk.CreateSkill {
  name = "tj325__shajue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj325__shajue"] = "杀绝",
  [":tj325__shajue"] = "锁定技，其他角色进入濒死状态时，你获得1枚“暴戾”标记，若其体力小于0，则获得使其进入濒死状态的牌。",

  ["@tj325__baoli"] = "暴戾",
}

tj325__shajue:addEffect(fk.EnterDying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tj325__shajue.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj325__baoli", 1)
    if target.hp < 0 and data.damage and data.damage.card and room:getCardArea(data.damage.card) == Card.Processing then
      room:obtainCard(player, data.damage.card, true, fk.ReasonJustMove, player, tj325__shajue.name)
    end
  end
})

return tj325__shajue
