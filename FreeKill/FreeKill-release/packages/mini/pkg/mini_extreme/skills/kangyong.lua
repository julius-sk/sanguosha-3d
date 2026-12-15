local kangyong = fk.CreateSkill {
  name = "mini__kangyong",
  tags = { Skill.Force },
}

Fk:loadTranslationTable{
  ["mini__kangyong"] = "亢勇",
  [":mini__kangyong"] = "<a href='ForceSkill'>奋武技</a>，出牌阶段，你可以失去1点体力，亮出牌堆顶X张牌；"..
  "当你受到伤害后，你可以亮出牌堆顶X张牌（X为你已损失体力值）。若如此做，你选择其中一张牌并令一名其他角色选择一项："..
  "1.你获得选择的牌，其本回合不能使用或打出此牌颜色相同的牌；"..
  "2.你获得未选择的牌，本回合你对其使用这些牌无距离次数限制。",

  ["#mini__kangyong"] = "亢勇：失去1点体力，亮出牌堆顶的牌，令一名其他角色选择一项",
  ["#mini__kangyong-invoke"] = "亢勇：你可以亮出牌堆顶的牌，令一名其他角色选择一项",
  ["#mini__kangyong-choose"] = "亢勇：选择其中一张牌并令一名角色选择一项",
  ["mini__kangyong1"] = "%src获得%arg，你本回合不能使用打出此颜色牌",
  ["mini__kangyong2"] = "%src获得%arg之外的牌，其本回合对你使用这些牌无距离次数限制",
  ["@mini__kangyong-turn"] = "亢勇",
  ["@mini__kangyong-inhand-turn"] = "亢勇",

  ["$mini__kangyong1"] = "任亢勇而随扈，吾当为曹公之樊哙！",
  ["$mini__kangyong2"] = "勇猛壮烈，何甘落于人后？"
}

local miniUtil = require "packages.mini.mini_util"
miniUtil.addForceSkillEffect(kangyong)

kangyong:addEffect("active", {
  anim_type = "offensive",
  times = function(self, player)
    return 1 + player:getMark("mini__kangyong_force_times-round") - player:usedSkillTimes(kangyong.name, Player.HistoryRound)
  end,
  prompt = function (self, player)
    return "#mini__kangyong:::" .. (player:usedSkillTimes(kangyong.name, Player.HistoryPhase) + 1)
  end,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(kangyong.name, Player.HistoryRound) < (1 + player:getMark("mini__kangyong_force_times-round"))
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    if (self.interaction or {}).data ~= 1 then
      room:loseHp(player, 1, kangyong.name, player)
    end
    if player.dead or not player:isWounded() then return end
    local cards = room:getNCards(player:getLostHp())
    room:turnOverCardsFromDrawPile(player, cards, kangyong.name)
    if #room:getOtherPlayers(player, false) == 0 then
      room:cleanProcessingArea(cards)
      return
    end
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
        pattern = tostring(Exppattern{ id = cards }),
      skill_name = kangyong.name,
      prompt = "#mini__kangyong-choose",
      cancelable = false,
      expand_pile = cards,
    })
    to = to[1]
    local choice = room:askToChoice(to, {
      choices = {
        "mini__kangyong1:"..player.id.."::"..Fk:getCardById(card[1]):toLogString(),
        "mini__kangyong2:"..player.id.."::"..Fk:getCardById(card[1]):toLogString(),
      },
      skill_name = kangyong.name,
    })
    if choice[15] == "1" then
      if Fk:getCardById(card[1]).color ~= Card.NoColor then
        room:addTableMarkIfNeed(to, "@mini__kangyong-turn", Fk:getCardById(card[1]):getColorString())
      end
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, kangyong.name, nil, true, player)
      room:cleanProcessingArea(cards)
    else
      table.removeOne(cards, card[1])
      if #cards > 0 then
        for _, id in ipairs(cards) do
          room:setCardMark(Fk:getCardById(id), "@mini__kangyong-inhand-turn", Fk:translate(to.general))
        end
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, kangyong.name, nil, true, player,
          { "mini__kangyong-inhand-turn", to.id })
      end
      room:cleanProcessingArea(card)
    end
  end,
})

kangyong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(kangyong.name) and player:isWounded() and
      player:usedSkillTimes(kangyong.name, Player.HistoryRound) < (1 + player:getMark("mini__kangyong_force_times-round"))
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = kangyong.name,
      prompt = "#mini__kangyong-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local skill = Fk.skills[kangyong.name]
    skill.interaction = skill.interaction or {}
    skill.interaction.data = 1
    skill:onUse(player.room, {
      from = player,
      tos = {},
    })
  end,
})

kangyong:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("@mini__kangyong-turn"), card:getColorString())
  end,
  prohibit_response = function(self, player, card)
    return card and table.contains(player:getTableMark("@mini__kangyong-turn"), card:getColorString())
  end,
})

kangyong:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.find(data.tos, function (p)
      return data.card:getMark("mini__kangyong-inhand-turn") == p.id
    end)
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

kangyong:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and to and card:getMark("mini__kangyong-inhand-turn") == to.id
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and to and card:getMark("mini__kangyong-inhand-turn") == to.id
  end,
})

return kangyong
