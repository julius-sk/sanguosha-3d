-- 史阿 (tj357__shia) / 击格 (tj357__jige)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jige.lua (FreeKill community package, GPL-3.0)

local tj357__jige = fk.CreateSkill {
  name = "tj357__jige",
}

Fk:loadTranslationTable{
  ["tj357__jige"] = "击格",
  [":tj357__jige"] = "当【杀】对你生效前，你可以打出一张点数大于此【杀】的【杀】，抵消之。当你使用【杀】对其他角色造成伤害时，你可以弃置你与其手牌中所有的【杀】，令此伤害+X（X为你弃置的牌数减其弃置的牌数）。",

  ["#tj357__jige-ask"] = "击格：你可以打出一张点数大于%arg的【杀】，抵消此【杀】",
  ["#tj357__jige-discard"] = "击格：是否弃置你和 %dest 手牌中所有【杀】，令伤害增加你多弃置的牌数？",

}

tj357__jige:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj357__jige.name) and
      data.card.trueName == "slash" and data.card.number > 0 and data.card.number < 13 and
      #player:getHandlyIds() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getHandlyIds(), function (id)
      return Fk:getCardById(id).trueName == "slash" and Fk:getCardById(id).number > data.card.number and
        not player:prohibitResponse(Fk:getCardById(id))
    end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      skill_name = tj357__jige.name,
      pattern = tostring( Exppattern{ id = ids } ),
      include_equip = true,
      prompt = "#tj357__jige-ask:::"..data.card.number,
      cancelable = true,
      expand_pile = table.filter(ids, function (id)
        return not table.contains(player:getCardIds("he"), id)
      end),
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:responseCard({
      responseToEvent = nil,
      from = player,
      card = Fk:getCardById(event:getCostData(self).cards[1]),
    })
    data.extra_data = data.extra_data or {}
    data.extra_data.tj357__jige = data.extra_data.tj357__jige or {}
    table.insertIfNeed(data.extra_data.tj357__jige, player)
  end,
})

tj357__jige:addEffect(fk.PreCardEffect, {
  can_refresh = function (self, event, target, player, data)
    return data.to == player and data.extra_data and table.contains(data.extra_data.tj357__jige or {}, player)
  end,
  on_refresh =function (self, event, target, player, data)
    data.isCancellOut = true
  end,
})

tj357__jige:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj357__jige.name) and
      data.card and data.card.trueName == "slash" and
      not (player:isKongcheng() and data.to:isKongcheng())
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj357__jige.name,
      prompt = "#tj357__jige-discard::"..data.to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards1 = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id).trueName == "slash" and not player:prohibitDiscard(id)
    end)
    room:throwCard(cards1, tj357__jige.name, player, player)
    local cards2 = table.filter(data.to:getCardIds("h"), function (id)
      return Fk:getCardById(id).trueName == "slash" and not data.to:prohibitDiscard(id)
    end)
    room:throwCard(cards2, tj357__jige.name, data.to, player)
    if #cards1 > #cards2 then
      data:changeDamage(#cards1 - #cards2)
    end
  end,
})

-- AI 1：被非队友的【杀】指定时，打出点数够大的最不值钱的【杀】抵消
tj357__jige:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if e and e.data.from and ai:isFriend(e.data.from) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

-- AI 2：对敌人造成伤害时，若自己手里的【杀】比对方（按手牌数估计：约四张里一张【杀】）多，就弃【杀】加伤
tj357__jige:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local id = tonumber(ai.data[2]:split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    if not (to and ai:isEnemy(to)) then return false end
    local mine = #table.filter(ai.player:getCardIds("h"), function(cid)
      return Fk:getCardById(cid).trueName == "slash" and not ai.player:prohibitDiscard(cid)
    end)
    return mine >= 1 and mine > to:getHandcardNum() // 4
  end,
})

return tj357__jige
