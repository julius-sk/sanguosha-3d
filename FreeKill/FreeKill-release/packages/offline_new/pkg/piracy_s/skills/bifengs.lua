
local bifengs = fk.CreateSkill{
  name = "ofl__bifengs",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__bifengs"] = "蔽锋",
  [":ofl__bifengs"] = "锁定技，当你每回合第至少X次发动除此技能以外的技能时，你选择一项：1.失去1点体力；2.减1点体力上限（X为你的体力上限）。",
}

bifengs:addEffect(fk.SkillEffect, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bifengs.name) and
      data.skill:isPlayerSkill(player) and data.skill:getSkeleton().name ~= bifengs.name and not data.skill.is_delay_effect and
      player:getMark("ofl__bifengs-turn") >= player.maxHp
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "loseHp", "loseMaxHp" },
      skill_name = bifengs.name,
    })
    if choice == "loseMaxHp" then
      room:changeMaxHp(player, -1)
    else
      room:loseHp(player, 1, bifengs.name)
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(bifengs.name, true) and
      data.skill:isPlayerSkill(player) and data.skill:getSkeleton().name ~= bifengs.name and not data.skill.is_delay_effect
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "ofl__bifengs-turn", 1)
  end,
})

return bifengs
