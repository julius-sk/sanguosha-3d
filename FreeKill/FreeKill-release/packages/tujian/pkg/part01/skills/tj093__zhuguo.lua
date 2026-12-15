-- General: tj093__weifeng (魏讽)  Skill: tj093__zhuguo (蛀国)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhuguo.lua (GPL-3.0)
local zhuguo = fk.CreateSkill {
  name = "tj093__zhuguo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj093__zhuguo"] = "蛀国",
  [":tj093__zhuguo"] = "锁定技，每回合限三次，有牌置入牌堆后，你从牌堆底摸两张牌。",

}

zhuguo:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  times = function (self, player)
    return 3 - player:usedSkillTimes(zhuguo.name)
  end,
  can_trigger = function(self, event, target, player, data)
    --目前没有同时移除并加入牌堆牌的技能（一般过处理区），暂且偷懒
    --观星类技能可以发动、洗牌不能发动
    return player:hasSkill(zhuguo.name) and player:usedSkillTimes(zhuguo.name) < 3 and
      table.find(data, function(move)
        return move.toArea == Card.DrawPile and #move.moveInfo > 0
      end) ~= nil
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, zhuguo.name, "bottom")
  end,
})

return zhuguo
