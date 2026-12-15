-- General: tj254__zhouyi (周夷)  Skill: 氓情
-- original (attached-skill layout follows shzl/pkg/wind/skills/huangtian.lua)
-- The active part other characters use lives in tj254__mangqing_active.lua (skill "tj254__mangqing_active&").

local mangqing = fk.CreateSkill {
  name = "tj254__mangqing",
  attached_skill_name = "tj254__mangqing_active&",
}

Fk:loadTranslationTable{
  ["tj254__mangqing"] = "氓情",
  [":tj254__mangqing"] = "每名角色的出牌阶段限两次，其可以交给你一张牌，然后你可以使用此牌，并令其本回合的手牌上限和攻击范围+1。若此牌是装备牌或此牌造成了伤害，你与其各摸一张牌。",

  ["@tj254__mangqing-turn"] = "氓情",
}

-- attack range bonus granted to the giver for this turn
mangqing:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@tj254__mangqing-turn")
  end,
})

mangqing:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("@tj254__mangqing-turn")
  end,
})

return mangqing
