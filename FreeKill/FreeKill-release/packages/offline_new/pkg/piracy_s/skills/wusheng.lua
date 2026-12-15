
local wusheng = fk.CreateSkill{
  name = "ofl__wusheng",
}

Fk:loadTranslationTable{
  ["ofl__wusheng"] = "武圣",
  [":ofl__wusheng"] = "你可以将红色牌当【杀】使用或打出；你的<font color='red'>♦</font>【杀】无距离限制，"..
  "你的<font color='red'>♥</font>【杀】可以多选择一个目标。",

  ["#ofl__wusheng"] = "武圣：你可以将红色牌当【杀】使用或打出",
  ["#ofl__wusheng-choose"] = "武圣：你可以为此%arg额外指定一个目标",
}

wusheng:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#ofl__wusheng",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = wusheng.name
    c:addSubcard(cards[1])
    return c
  end,
})

wusheng:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card)
    return player:hasSkill(wusheng.name) and card and card:matchVSPattern("slash|.|diamond")
  end
})

wusheng:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wusheng.name) and
      data.card.trueName == "slash" and data.card.suit == Card.Heart and
      #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = data:getExtraTargets(),
      min_num = 1,
      max_num = 1,
      prompt = "#ofl__wusheng-choose:::"..data.card:toLogString(),
      skill_name = wusheng.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos[1])
  end,
})

return wusheng
