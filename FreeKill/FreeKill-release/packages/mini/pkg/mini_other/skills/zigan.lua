
local zigan = fk.CreateSkill{
  name = "mini__zigan",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    local nums = { 3, 3, 1 }
    for _, n in ipairs(player:getTableMark(self.name)) do
      nums[n] = nums[n] - 1
    end
    return "mini__zigan_inner:"..nums[1]..":"..nums[2]..":"..nums[3]
  end,
}

Fk:loadTranslationTable{
  ["mini__zigan"] = "自感",
  [":mini__zigan"] = "锁定技，你拥有以下效果：1.摸牌阶段摸牌数+3；2.手牌上限+3；3.出牌阶段使用【杀】的次数+1。"..
  "当你受到伤害后，随机一项不为0的数值-1，直到你下个回合结束。",

  [":mini__zigan_inner"] = "锁定技，你拥有以下效果：1.摸牌阶段摸牌数+{1}；2.手牌上限+{2}；3.出牌阶段使用【杀】的次数+{3}。"..
  "当你受到伤害后，随机一项不为0的数值-1，直到你下个回合结束。",

  ["$mini__zigan1"] = "不要挣扎了，你是不可能赢我的，哈哈哈哈。",
  ["$mini__zigan2"] = "我乃世界第三、文明古国的英勇大白象是也！",
}

zigan:addEffect(fk.Damaged, {
  anim_type = "negative",
  on_use = function (self, event, target, player, data)
    local room = player.room
    local nums = { 3, 3, 1 }
    for _, n in ipairs(player:getTableMark(zigan.name)) do
      nums[n] = nums[n] - 1
    end
    local choices = table.filter({ 1, 2, 3 }, function (n)
      return nums[n] > 0
    end)
    if #choices > 0 then
      room:addTableMark(player, zigan.name, room:tableRandomPick(choices))
    end
  end,
})

zigan:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 3 - #table.filter(player:getTableMark(zigan.name), function (n)
      return n == 1
    end)
  end,
})

zigan:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(zigan.name) then
      return 3 - #table.filter(player:getTableMark(zigan.name), function (n)
        return n == 2
      end)
    end
  end,
})

zigan:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if player:hasSkill(zigan.name) and card and card.trueName == "slash" then
      return 1 - #table.filter(player:getTableMark(zigan.name), function (n)
        return n == 3
      end)
    end
  end,
})

zigan:addEffect(fk.TurnEnd, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, zigan.name, 0)
  end,
})

return zigan
