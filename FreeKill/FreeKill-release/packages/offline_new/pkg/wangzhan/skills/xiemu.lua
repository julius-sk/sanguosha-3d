
local xiemu = fk.CreateSkill {
  name = "wzzz__xiemu",
  attached_skill_name = "wzzz__xiemu&",
}

Fk:loadTranslationTable{
  ["wzzz__xiemu"] = "协穆",
  [":wzzz__xiemu"] = "其他角色出牌阶段限一次，其可以交给你一张基本牌并展示之，然后你可以令其本回合攻击范围+1。",

  ["#wzzz__xiemu-ask"] = "协穆：是否令 %dest 本回合攻击范围+1？",
}

xiemu:addEffect("atkrange", {
  correct_func = function (self, from, to)
    return from:getMark("wzzz__xiemu-turn")
  end,
})

return xiemu
