-- General: 关樾 (tj176__guanyue) / Skill: 兴门 (tj176__xingmen)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xingmen.lua (FreeKill community package, GPL-3.0)
local tj176__xingmen = fk.CreateSkill {
  name = "tj176__xingmen",
}

Fk:loadTranslationTable{
  ["tj176__xingmen"] = "兴门",
  [":tj176__xingmen"] = "当你因“守执”弃置牌时，你可以回复1点体力；当你摸牌时，若摸的牌数多于一张，你使用这些牌中的红色牌不能被响应。",

  ["#tj176__xingmen_recover"] = "兴门：你可以回复1点体力",
  ["@@tj176__xingmen-inhand"] = "兴门",

}

tj176__xingmen:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj176__xingmen.name) and player:isWounded() then
      for _, move in ipairs(data) do
        if move.from == player and (move.skillName == "tj176__shouzhi" or move.skillName == "tj176__shouzhiEX") and move.moveReason == fk.ReasonDiscard then
          return true
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj176__xingmen.name,
      prompt = "#tj176__xingmen_recover",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = tj176__xingmen.name,
    }
  end,

  can_refresh = function (self, event, target, player, data)
    if player:hasSkill(tj176__xingmen.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand and move.moveReason == fk.ReasonDraw and #move.moveInfo > 1 then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Player.Hand and move.moveReason == fk.ReasonDraw and #move.moveInfo > 1 then
        for _, info in ipairs(move.moveInfo) do
          local c = Fk:getCardById(info.cardId)
          if c.color == Card.Red and table.contains(player:getCardIds("h"), info.cardId) then
            room:setCardMark(c, "@@tj176__xingmen-inhand", 1)
          end
        end
      end
    end
  end,
})

tj176__xingmen:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #Card:getIdList(data.card) > 0 and
      table.every(Card:getIdList(data.card), function (id)
        return Fk:getCardById(id):getMark("@@tj176__xingmen-inhand") > 0
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data:setDisresponsive()
  end,
})

-- AI：回复体力，纯收益
tj176__xingmen:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

return tj176__xingmen
