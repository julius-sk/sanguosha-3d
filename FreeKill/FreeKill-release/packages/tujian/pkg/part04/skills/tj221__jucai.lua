-- General: 顾雍 (tj221__guyong)
-- Skill: 举才 (tj221__jucai)
-- original (attached-skill layout after shzl/pkg/wind/skills/huangtian.lua)
-- The active part used by other players is in tj221__jucai_active.lua ("tj221__jucai_active&").

local jucai = fk.CreateSkill{
  name = "tj221__jucai",
  attached_skill_name = "tj221__jucai_active&",
}

Fk:loadTranslationTable{
  ["tj221__jucai"] = "举才",
  [":tj221__jucai"] = "每名角色的出牌阶段限一次，其可以交给你一张牌，然后你可以使用此牌，并令其本回合的攻击范围+X（X为你装备区里的牌数）。若此牌是装备牌/此牌造成了伤害，你与其各获得1点护甲/各摸两张牌。",

  ["@tj221__jucai-turn"] = "举才 范围+",
}

jucai:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@tj221__jucai-turn")
  end,
})

return jucai
