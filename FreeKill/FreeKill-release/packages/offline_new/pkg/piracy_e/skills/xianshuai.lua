
local xianshuai = fk.CreateSkill {
  name = "ofl_shi__xianshuai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__xianshuai"] = "先率",
  [":ofl_shi__xianshuai"] = "锁定技，你回合内使用与〖凶图〗展示颜色相同的牌无次数限制，且因〖凶图〗获得的牌不计入手牌上限。",

  ["$ofl_shi__xianshuai1"] = "吾不为陛下分忧，谁为陛下分忧？",
  ["$ofl_shi__xianshuai2"] = "臣即率兵马、征伐曹魏。",
}

xianshuai:addEffect(fk.PreCardUse, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xianshuai.name) and
      player.room:getCurrent() == player and player:getMark("@[suits]ofl_shi__xiongtus-turn") ~= 0 then
      local mark = player:getTableMark("@[suits]ofl_shi__xiongtus-turn")
      if data.card.color == Card.Black then
        return table.contains(mark, Card.Spade) or table.contains(mark, Card.Club)
      elseif data.card.color == Card.Red then
        return table.contains(mark, Card.Heart) or table.contains(mark, Card.Diamond)
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

xianshuai:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    if player:hasSkill(xianshuai.name) and Fk:currentRoom():getCurrent() == player and
      player:getMark("@[suits]ofl_shi__xiongtus-turn") ~= 0 and card then
      local mark = player:getTableMark("@[suits]ofl_shi__xiongtus-turn")
      if card.color == Card.Black then
        return table.contains(mark, Card.Spade) or table.contains(mark, Card.Club)
      elseif card.color == Card.Red then
        return table.contains(mark, Card.Heart) or table.contains(mark, Card.Diamond)
      end
    end
  end,
})

xianshuai:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    if player:hasSkill(xianshuai.name) then
      return card:getMark("@@ofl_shi__xiongtus-inhand") > 0
    end
  end,
})

return xianshuai
