-- General: tj253__zhangyao (张媱)  Skill: 夕颜
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiyan.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：集齐四种花色时展示并获得所有“怨”（牌面没有「可以」）；之后可以发动一次“怨语”；死亡时可以把“怨”交给一名其他角色。

local xiyan = fk.CreateSkill {
  name = "tj253__xiyan",
}

Fk:loadTranslationTable{
  ["tj253__xiyan"] = "夕颜",
  [":tj253__xiyan"] = "当有牌置入“怨”时，若“怨”包含所有花色，你展示之并获得所有“怨”，然后你可以发动一次“怨语”。若此回合是你的回合，你于本回合手牌上限+4且使用牌无次数限制；若不是你的回合，你可令当前回合角色本回合手牌上限-4且本回合不能使用基本牌。你死亡时，你可以将所有的“怨”交给一名其他角色。",

  ["#tj253__xiyan-debuff"] = "夕颜：是否令 %dest 本回合不能使用基本牌且手牌上限-4？",
  ["#tj253__xiyan-give"] = "夕颜：你可以将所有的“怨”交给一名其他角色",
  ["@@tj253__xiyan_prohibit-turn"] = "夕颜 禁基本牌",
}

xiyan:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiyan.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerSpecial and move.specialName == "tj253__yuan" then
          local suits = {}
          for _, id in ipairs(player:getPile("tj253__yuan")) do
            table.insertIfNeed(suits, Fk:getCardById(id).suit)
          end
          table.removeOne(suits, Card.NoSuit)
          return #suits > 3
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- 「直到你发动夕颜」：清掉怨语的记录
    room:setPlayerMark(player, "tj253__yuanyu_targets", 0)
    local ids = table.simpleClone(player:getPile("tj253__yuan"))
    room:showCards(ids, player)
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, xiyan.name, nil, true, player)
    if player.dead then return end
    local yuanyu = Fk.skills["tj253__yuanyu"]
    if yuanyu and player:hasSkill("tj253__yuanyu") and room:askToSkillInvoke(player, {
      skill_name = "tj253__yuanyu",
      prompt = "#tj253__yuanyu-invoke",
    }) then
      yuanyu:use(event, player, player, data)
      if player.dead then return end
    end
    local current = room.current
    if current and not current.dead and current.phase ~= Player.NotActive then
      if current == player then
        room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 4)
        room:addPlayerMark(player, "tj253__xiyan_targetmod-turn")
      elseif room:askToSkillInvoke(player, {
        skill_name = xiyan.name,
        prompt = "#tj253__xiyan-debuff::" .. current.id,
      }) then
        room:addPlayerMark(current, MarkEnum.MinusMaxCardsInTurn, 4)
        room:addPlayerMark(current, "@@tj253__xiyan_prohibit-turn")
      end
    end
  end,
})

xiyan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj253__xiyan_targetmod-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

xiyan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:getMark("tj253__xiyan_targetmod-turn") > 0
  end,
})

xiyan:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:getMark("@@tj253__xiyan_prohibit-turn") > 0 and card and card.type == Card.TypeBasic
  end,
})

xiyan:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiyan.name, false, true) and #player:getPile("tj253__yuan") > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj253__xiyan-give",
      skill_name = xiyan.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(player:getPile("tj253__yuan"), Card.PlayerHand, event:getCostData(self).tos[1], fk.ReasonGive, xiyan.name, nil, false, player)
  end,
})

-- AI：限制当前回合角色只对敌人；死亡时把“怨”交给一名队友
xiyan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})
xiyan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local to = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    return to and { to } or {}, 1
  end,
})

return xiyan
