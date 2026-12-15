
local bingyi = fk.CreateSkill {
  name = "wzzz__bingyi",
}

Fk:loadTranslationTable{
  ["wzzz__bingyi"] = "秉壹",
  [":wzzz__bingyi"] = "结束阶段，你可以展示所有手牌，若其中红色牌/黑色牌更多，你选择至多等量名角色并观看牌堆顶/牌堆底等量张牌，"..
  "然后将这些牌分配给这些角色各一张。",

  ["#wzzz__bingyi-invoke"] = "秉壹：展示所有手牌，若两种颜色不同，则可将牌分配给角色",
  ["#wzzz__bingyi-choose"] = "秉壹：选择至多%arg名角色，将牌堆中等量牌分配给这些角色各一张",

  ["$wzzz__bingyi1"] = "百尺竿头，更进一步！",
  ["$wzzz__bingyi2"] = "一生精业，未曾变过。",
}

bingyi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bingyi.name) and player.phase == Player.Finish and
      not player:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = bingyi.name,
      prompt = "#wzzz__bingyi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local red, black = 0, 0
    for _, id in ipairs(player:getCardIds("h")) do
      if Fk:getCardById(id).color == Card.Red then
        red = red + 1
      elseif Fk:getCardById(id).color == Card.Black then
        black = black + 1
      end
    end
    player:showCards(player:getCardIds("h"))
    if red == black or player.dead then return end
    local n = red > black and red or black
    local tos = room:askToChoosePlayers(player, {
      skill_name = bingyi.name,
      min_num = 1,
      max_num = n,
      targets = room.alive_players,
      prompt = "#wzzz__bingyi-choose:::" .. n,
      cancelable = true,
    })
    if #tos > 0 then
      local cards = room:getNCards(#tos, red > black and "top" or "bottom")
      room:askToYiji(player, {
        cards = cards,
        targets = tos,
        skill_name = bingyi.name,
        min_num = #cards,
        max_num = #cards,
        expand_pile = cards,
        single_max = 1,
      })
    end
  end,
})

return bingyi
