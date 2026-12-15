-- General: 邓晚棠 (tj228__dengwantang)
-- Skill: 承宠 (tj228__chengchong)
-- adapted from tenyear/pkg/tenyear_huicui/skills/chengchong.lua (GPL-3.0)
local tj228__chengchong = fk.CreateSkill {
  name = "tj228__chengchong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj228__chengchong"] = "承宠",
  [":tj228__chengchong"] = "锁定技，当你不以此技能获得牌时，若你的手牌中红色牌数不小于黑色牌数，你摸1张牌，然后若你武将牌上有“黛”且你当前手牌中有可以对其他角色使用的黑色牌，你使用其中一张牌（无距离与次数限制）。",

  ["#tj228__chengchong-use"] = "承宠：请对其他角色使用一张黑色手牌（无距离与次数限制）",
}

tj228__chengchong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj228__chengchong.name) then
      local isGainOtherCard = false
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= tj228__chengchong.name then
          isGainOtherCard = true
          break
        end
      end
      if not isGainOtherCard then
        return false
      end
      local colorDiff = 0
      for _, cardId in ipairs(player:getCardIds("h")) do
        local card = Fk:getCardById(cardId)
        if card.color == Card.Red then
          colorDiff = colorDiff + 1
        elseif card.color == Card.Black then
          colorDiff = colorDiff - 1
        end
      end
      return colorDiff >= 0
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj228__chengchong.name)
    if player.dead or #player:getPile("tj228__daijia_pile") == 0 then return end
    local others = table.map(room:getOtherPlayers(player, false), Util.IdMapper)
    if #others == 0 then return end
    local extra_data = {
      bypass_distances = true,
      bypass_times = true,
      extraUse = true,
      exclusive_targets = others,
    }
    local ids = table.filter(player:getCardIds("h"), function (id)
      local card = Fk:getCardById(id)
      return card.color == Card.Black and #card:getAvailableTargets(player, extra_data) > 0
    end)
    if #ids == 0 then return end
    room:askToUseRealCard(player, {
      pattern = ids,
      skill_name = tj228__chengchong.name,
      prompt = "#tj228__chengchong-use",
      extra_data = extra_data,
      cancelable = false,
    })
  end,
})

return tj228__chengchong
