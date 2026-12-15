-- General: tj339__qiliubei (起刘备)  Skill: tj339__zhenqiao (振鞘)
-- adapted from jsrg/beginning/skills/zhenqiao.lua
local zhenqiao = fk.CreateSkill {
  name = "tj339__zhenqiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj339__zhenqiao"] = "振鞘",
  [":tj339__zhenqiao"] = "锁定技，你的攻击范围+1；当你使用【杀】指定目标后，若你的装备区里没有武器牌，你令此【杀】的结算执行两次。",

}

zhenqiao:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhenqiao.name) and
      data.card.trueName == "slash" and data.firstTarget and #player:getEquipments(Card.SubtypeWeapon) == 0
  end,
  on_use = function(self, event, target, player, data)
    data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
  end,
})

zhenqiao:addEffect("atkrange", {
  correct_func = function(self, from, to)
    if from:hasSkill(zhenqiao.name) then
      return 1
    end
  end,
})

return zhenqiao
