-- General: tj315__simahui (司马徽)  Skill: 隐士
-- adapted from tenyear/pkg/tenyear_huicui/skills/yinshi.lua (FreeKill community package, GPL-3.0)

local tj315__yinshi = fk.CreateSkill {
  name = "tj315__yinshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj315__yinshi"] = "隐士",
  [":tj315__yinshi"] = "锁定技，若你没有龙印、凤印且没装备防具，防止你受到的属性伤害和锦囊牌造成的伤害。",

}

tj315__yinshi:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj315__yinshi.name) and target == player and
      (data.damageType ~= fk.NormalDamage or
      (data.card and data.card.type == Card.TypeTrick)) and
      player:getMark("@@tj315__dragon_mark") == 0 and player:getMark("@@tj315__phoenix_mark") == 0 and
      #player:getEquipments(Card.SubtypeArmor) == 0
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})

return tj315__yinshi
