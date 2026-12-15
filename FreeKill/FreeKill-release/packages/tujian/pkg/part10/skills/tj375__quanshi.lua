-- General: 陈祗 (tj375__chenzhi) / Skill: 权势 (tj375__quanshi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/quanshi.lua (GPL-3.0)
local tj375__quanshi = fk.CreateSkill {
  name = "tj375__quanshi",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj375__quanshi"] = "权势",
  [":tj375__quanshi"] = "转换技，当你使用牌时，你可以：①摸此牌名字数张牌，令此牌不可响应，若此牌未造成伤害则此技能本回合失效；②弃置此牌名字数张牌，令此牌不可响应，若此牌造成伤害则此技能本回合失效。",

  [":tj375__quanshi_yang"] = "转换技，你使用牌时可以令此牌不可响应，"..
    "<font color=\"#E0DB2F\">阳：摸此牌名字数张牌，若此牌未造成伤害，此技能本回合失效；</font>"..
    "阴：弃此牌名字数张牌，若此牌造成伤害，此技能本回合失效。",
  [":tj375__quanshi_yin"] = "转换技，你使用牌时可以令此牌不可响应，"..
    "阳：摸此牌名字数张牌，若此牌未造成伤害，此技能本回合失效；"..
    "<font color=\"#E0DB2F\">阴：弃此牌名字数张牌，若此牌造成伤害，此技能本回合失效。</font>",

  ["#tj375__quanshi-yang"] = "权势：摸%arg2张牌令%arg无法响应，若未造成伤害，此技能本回合失效",
  ["#tj375__quanshi-yin"] = "权势：弃%arg2张牌令%arg无法响应，若造成伤害，此技能本回合失效",

}

tj375__quanshi:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj375__quanshi.name) and
      (player:getSwitchSkillState(tj375__quanshi.name, false) == fk.SwitchYang or
      #player:getCardIds("he") >= data.card:getNameLength())
  end,
  on_cost = function(self, event, target, player, data)
    local n = data.card:getNameLength()
    if player:getSwitchSkillState(tj375__quanshi.name, false) == fk.SwitchYang then
      return player.room:askToSkillInvoke(player, {
        skill_name = tj375__quanshi.name,
        prompt = "#tj375__quanshi-yang" .. ":::" .. data.card:toLogString() .. ":" .. tostring(n),
      })
    else
      local cards = player.room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = tj375__quanshi.name,
        prompt = "#tj375__quanshi-yin" .. ":::" .. data.card:toLogString() .. ":" .. tostring(n),
        cancelable = true,
        skip = true,
      })
      if #cards == n then
        event:setCostData(self, { cards = cards })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
    local n = data.card:getNameLength()
    if player:currentSwitchState() == fk.SwitchYang then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj375__quanshi_yang = player
      player:drawCards(n, tj375__quanshi.name)
    else
      data.extra_data = data.extra_data or {}
      data.extra_data.tj375__quanshi_yin = player
      player.room:throwCard(event:getCostData(self).cards, tj375__quanshi.name, player, player)
    end
  end,
})

tj375__quanshi:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj375__quanshi.name, true) and data.extra_data and
      ((data.extra_data.tj375__quanshi_yang == player and not data.damageDealt) or
      (data.extra_data.tj375__quanshi_yin == player and data.damageDealt))
  end,
  on_use = function(self, event, target, player, data)
    player.room:invalidateSkill(player, tj375__quanshi.name, "-turn")
  end,
})

-- AI 阳（摸牌名字数张、不可响应）：纯收益，总是发动。
tj375__quanshi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- AI 阴（弃牌名字数张令其不可响应）：只为指定了敌人的伤害牌、且要弃的张数 ≤ 2 时弃最不值钱的牌（不弃【桃】）。
tj375__quanshi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return {}, 0 end
    local use = e.data
    local n = data.num or 1
    if n > 2 or not use.card.is_damage_card or
      not table.find(use.tos or {}, function(p) return ai:isEnemy(p) end) then
      return {}, 0
    end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach" and not table.contains(Card:getIdList(use.card), id)
    end)
    if #cards < n then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, n + 1), 1
  end,
})

return tj375__quanshi
