-- General: 阮籍 (tj083__ruanji) / Skill: 昭文 (tj083__zhaowen)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhaowen.lua (FreeKill community package, GPL-3.0)
local tj083__zhaowen = fk.CreateSkill {
  name = "tj083__zhaowen",
}

Fk:loadTranslationTable{
  ["tj083__zhaowen"] = "昭文",
  [":tj083__zhaowen"] = "出牌阶段开始时，你可以展示所有手牌。若如此做，你本回合：可以将其中的黑色牌当任意一张普通锦囊牌使用（每种牌名每回合限一次）；使用其中的红色牌时摸两张牌。",

  ["#tj083__zhaowen"] = "昭文：将一张黑色“昭文”牌当任意普通锦囊牌使用",
  ["@@tj083__zhaowen-inhand-turn"] = "昭文",
  ["#tj083__zhaowen-invoke"] = "昭文：你可以展示手牌，本回合其中黑色牌可以当任意锦囊牌使用，红色牌使用时摸两张牌",

}

tj083__zhaowen:addEffect("viewas", {
  pattern = ".|.|.|.|.|trick",
  prompt = "#tj083__zhaowen",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black|hand",
  },
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    return #selected == 0 and card.color == Card.Black and card:getMark("@@tj083__zhaowen-inhand-turn") > 0
  end,
  interaction_helper = function(self, player, selected_cards)
    local all_names = Fk:getAllCardNames("t")
    local names = player:getViewAsCardNames(tj083__zhaowen.name, all_names, selected_cards, player:getTableMark("tj083__zhaowen-turn"))
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return nil end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj083__zhaowen.name, cards)
  end,
  before_use = function(self, player, use)
    player.room:addTableMark(player, "tj083__zhaowen-turn", use.card.trueName)
  end,
  enabled_at_play = function(self, player)
    return table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).color == Card.Black and Fk:getCardById(id):getMark("@@tj083__zhaowen-inhand-turn") > 0
    end)
  end,
  enabled_at_response = function(self, player, response)
    return not response and table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).color == Card.Black and Fk:getCardById(id):getMark("@@tj083__zhaowen-inhand-turn") > 0
    end) and
    -- 不用 getViewAsCardNames：服务器端问【无懈可击】时没有当前请求，它会取到空的 handler 而报错
    Fk.currentResponsePattern ~= nil and table.find(Fk:getAllCardNames("t"), function(name)
      if table.contains(player:getTableMark("tj083__zhaowen-turn"), name) then return false end
      local c = Fk:cloneCard(name)
      c.skillName = tj083__zhaowen.name
      return Exppattern:Parse(Fk.currentResponsePattern):match(c) and not player:prohibitUse(c)
    end) ~= nil
  end,
})

tj083__zhaowen:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj083__zhaowen.name) and player.phase == Player.Play and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj083__zhaowen.name,
      prompt = "#tj083__zhaowen-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:showCards(player:getCardIds("h"))
    if not player.dead and not player:isKongcheng() then
      for _, id in ipairs(player:getCardIds("h")) do
        room:setCardMark(Fk:getCardById(id), "@@tj083__zhaowen-inhand-turn", 1)
      end
    end
  end,
})

tj083__zhaowen:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj083__zhaowen.name) and
      data.extra_data and data.extra_data.tj083__zhaowen_draw
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, tj083__zhaowen.name)
  end,
})

tj083__zhaowen:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.find(Card:getIdList(data.card), function(id)
      local card = Fk:getCardById(id)
      return card:getMark("@@tj083__zhaowen-inhand-turn") > 0 and card.color == Card.Red
    end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj083__zhaowen_draw = true
  end,
})

tj083__zhaowen:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj083__zhaowen
