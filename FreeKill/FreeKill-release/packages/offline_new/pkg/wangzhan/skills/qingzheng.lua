
local qingzheng = fk.CreateSkill({
  name = "wzzz__qingzheng",
  dynamic_desc = function (self, player, lang)
    if player:getMark("shuzhi") == self.name then
      return "wzzz__qingzheng_limited"
    end
  end,
})

Fk:loadTranslationTable{
  ["wzzz__qingzheng"] = "清正",
  [":wzzz__qingzheng"] = "出牌阶段开始时，你可以弃置你手牌中一种花色的所有牌并选择一名其他角色观看你的手牌，"..
  "然后你观看其手牌并弃置其中一种花色的所有牌，若其被弃置的牌数小于你弃置的牌数，你对其造成1点伤害。",

  [":wzzz__qingzheng_limited"] = "限定技，出牌阶段开始时，你可以弃置你手牌中一种花色的所有牌并选择一名其他角色观看你的手牌，"..
  "然后你观看其手牌并弃置其中一种花色的所有牌，若其被弃置的牌数小于你弃置的牌数，你对其造成1点伤害。",

  ["#wzzz__qingzheng-invoke"] = "清正：弃置一种花色的手牌，然后选择一名其他角色，观看其手牌并弃置一种花色的牌",
  ["#wzzz__qingzheng-choose"] = "清正：选择一名其他角色，观看其手牌并弃置其中一种花色",
  ["#wzzz__qingzheng-throw"] = "清正：弃置 %dest 一种花色的手牌，若弃置张数小于%arg，对其造成伤害",

  ["$wzzz__qingzheng1"] = "立威行严法，肃佞正国纲！",
  ["$wzzz__qingzheng2"] = "悬杖分五色，治法扬清名。",
}

local U = require "packages.utility.utility"

qingzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingzheng.name) and player.phase == Player.Play and
      not player:isKongcheng() and
      (player:getMark("shuzhi") ~= qingzheng.name or player:usedSkillTimes(qingzheng.name, Player.HistoryGame) == 0)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local listNames = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local listCards = { {}, {}, {}, {} }
    for _, id in ipairs(player:getCardIds("h")) do
      local suit = Fk:getCardById(id).suit
      if suit ~= Card.NoSuit and not player:prohibitDiscard(id) then
        table.insertIfNeed(listCards[suit], id)
      end
    end
    local choices = U.askForChooseCardList(room, player, listNames, listCards, 1, 1, qingzheng.name, "#wzzz__qingzheng-invoke")
    if #choices == 1 then
      local to = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 1,
        prompt = "#wzzz__qingzheng-choose",
        skill_name = qingzheng.name,
      })
      if #to > 0 then
        event:setCostData(self, { tos = to, choice = choices[1],
          anim_type = player:getMark("shuzhi") ~= qingzheng.name and "control" or "big" })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local to = event:getCostData(self).tos[1]
    local n1 = 0
    local my_throw = table.filter(player:getCardIds("h"), function (id)
      return not player:prohibitDiscard(Fk:getCardById(id)) and Fk:getCardById(id):getSuitString(true) == choice
    end)
    if #my_throw > 0 then
      n1 = #my_throw
      room:throwCard(my_throw, qingzheng.name, player, player)
    end
    if to.dead then return end
    if not player:isKongcheng() then
      room:viewCards(to, {
        cards = player:getCardIds("h"),
        skill_name = qingzheng.name,
        prompt = "$ViewCardsFrom:" .. to.id,
      })
    end
    if to:isKongcheng() then return end
    local listNames = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local listCards = { {}, {}, {}, {} }
    for _, id in ipairs(to:getCardIds("h")) do
      local suit = Fk:getCardById(id).suit
      if suit ~= Card.NoSuit then
        table.insertIfNeed(listCards[suit], id)
      end
    end
    local to_throw = {}
    if next(listCards) then
      choice = U.askForChooseCardList(room, player, listNames, listCards, 1, 1, qingzheng.name,
        "#wzzz__qingzheng-throw::" .. to.id .. ":" .. #my_throw, false, false)
      if #choice == 1 then
        to_throw = table.filter(to:getCardIds("h"), function(id)
          return Fk:getCardById(id):getSuitString(true) == choice[1]
        end)
        room:throwCard(to_throw, qingzheng.name, to, player)
      end
    end
    if n1 > #to_throw and not to.dead then
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = qingzheng.name,
      }
    end
  end,
})

return qingzheng
