-- General: 谋小乔 (tj201__mouxiaoqiao) / Skill: 红颜 (tj201__hongyan)
-- adapted from mobile/pkg/mobile_mougong/skills/hongyan.lua (FreeKill community packages, GPL-3.0)
-- 新增：手牌上限 + 装备区♥牌数；失去牌时展示并可能摸牌（每回合以此法至多摸一张）。
local hongyan = fk.CreateSkill{
  name = "tj201__hongyan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj201__hongyan"] = "红颜",
  [":tj201__hongyan"] = "锁定技，你的♠手牌和你的♠判定牌的花色视为♥；你的手牌上限增加你装备区的红桃牌数；当一名角色的判定牌生效前，若此牌的判定结果为♥，你将此牌的判定结果改为由你指定的任意一种花色；当你失去一张牌时，若你本回合未以此法获得过牌，你展示此牌，然后若此牌的花色为♥，你摸一张牌。",

  ["#tj201__hongyan-choice"] = "红颜：修改 %dest 的“%arg”判定结果的花色",
}

hongyan:addEffect("filter", {
  card_filter = function(self, card, player, isJudgeEvent)
    return card.suit == Card.Spade and player:hasSkill(hongyan.name) and
      (isJudgeEvent or table.contains(player:getCardIds("h"), card.id))
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card.name, Card.Heart, card.number)
  end,
})

hongyan:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(hongyan.name) then
      return #table.filter(player:getCardIds("e"), function(id)
        return Fk:getCardById(id).suit == Card.Heart
      end)
    end
    return 0
  end,
})

hongyan:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(hongyan.name) and data.card.suit == Card.Heart
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local choice = room:askToChoice(player, {
      choices = suits,
      skill_name = hongyan.name,
      prompt = "#tj201__hongyan-choice::" .. data.who.id .. ":" .. data.reason,
    })
    local new_card = Fk:cloneCard(data.card.name, table.indexOf(suits, choice), data.card.number)
    new_card.skillName = hongyan.name
    new_card.id = data.card.id
    data.card = new_card
    room:sendLog{
      type = "#ChangedJudge",
      from = player.id,
      to = { data.who.id },
      arg2 = new_card:toLogString(),
      arg = hongyan.name,
    }
  end,
})

-- 失去牌：逐张展示，展示出♥（按失去前的花色算，♠手牌视为♥）就摸一张，本回合不再发动
hongyan:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(hongyan.name) or player:getMark("tj201__hongyan_drawn-turn") > 0 then return false end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local lost = {}
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            table.insert(lost, { info.cardId, info.fromArea })
          end
        end
      end
    end
    for _, pair in ipairs(lost) do
      if player.dead or player:getMark("tj201__hongyan_drawn-turn") > 0 then break end
      local id, area = pair[1], pair[2]
      room:showCards({ id }, player)
      local suit = Fk:getCardById(id, true).suit
      if suit == Card.Spade and area == Card.PlayerHand then suit = Card.Heart end
      if suit == Card.Heart then
        room:setPlayerMark(player, "tj201__hongyan_drawn-turn", 1)
        player:drawCards(1, hongyan.name)
      end
    end
  end,
})

return hongyan
