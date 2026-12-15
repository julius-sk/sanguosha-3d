
local yingzi = fk.CreateSkill({
  name = "mini_mou__yingzi",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mini_mou__yingzi"] = "英姿",
  [":mini_mou__yingzi"] = "锁定技，摸牌阶段，你每满足以下一项条件，你额外摸一张牌，本回合手牌上限+1和〖反间〗发动次数+1：<br>" ..
  "你的手牌数不少于2；你的体力值不少于2；你装备区的牌数不少于1。",

  ["$mini_mou__yingzi1"] = "交之总角，付之九州！",
  ["$mini_mou__yingzi2"] = "定策分两治，纵马饮三江！",
}

yingzi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
     return target == player and player:hasSkill(yingzi.name) and
      (player:getHandcardNum() > 1 or #player:getCardIds("e") > 0 or player.hp > 1)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    if player.hp > 1 then
      n = n + 1
    end
    if player:getHandcardNum() > 1 then
      n = n + 1
    end
    if #player:getCardIds("e") > 0 then
      n = n + 1
    end
    room:addPlayerMark(player, "mini_mou__yingzi-turn", n)
    data.n = data.n + player:getMark("mini_mou__yingzi-turn")
  end,
})

yingzi:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("mini_mou__yingzi-turn")
  end,
})

return yingzi
