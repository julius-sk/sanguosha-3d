-- General: 谋庞德 (tj281__moupangde) / Skill: 骁袭 (tj281__xiaoxi)
-- original (combo bookkeeping after tenyear/pkg/tenyear_wei/skills/xiaoben.lua, GPL-3.0)
-- needs the card "unexpectation" (出其不意, tenyear token package); without it only the draw happens
local xiaoxi = fk.CreateSkill {
  name = "tj281__xiaoxi",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj281__xiaoxi"] = "骁袭",
  [":tj281__xiaoxi"] = "连招技，（装备牌+伤害牌），摸一张牌然后可以将一张牌当【出其不意】使用，若造成伤害则你本局游戏计算与其他角色的距离-1，受伤角色直到其下回合结束时手牌上限-1。",

  ["@@tj281__xiaoxi"] = "骁袭 +伤害牌",
  ["@tj281__xiaoxi_distance"] = "骁袭 距离-",
  ["@tj281__xiaoxi_maxcards"] = "骁袭 上限-",
  ["#tj281__xiaoxi-invoke"] = "骁袭：是否摸一张牌，然后可以将一张牌当【出其不意】使用？",
  ["#tj281__xiaoxi-use"] = "骁袭：你可以将一张牌当【出其不意】使用",
}

xiaoxi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaoxi.name) and
      data.card.is_damage_card and
      (data.extra_data or {}).combo_skill and
      data.extra_data.combo_skill[xiaoxi.name]
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiaoxi.name,
      prompt = "#tj281__xiaoxi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, xiaoxi.name)
    if player.dead or player:isNude() or Fk.all_card_types["unexpectation"] == nil then return end
    local use = room:askToUseVirtualCard(player, {
      name = "unexpectation",
      skill_name = xiaoxi.name,
      prompt = "#tj281__xiaoxi-use",
      cancelable = true,
      card_filter = {
        n = 1,
        cards = player:getCardIds("he"),
      },
    })
    if use and use.damageDealt then
      if not player.dead then
        room:addPlayerMark(player, "@tj281__xiaoxi_distance", 1)
      end
      for _, p in ipairs(room:getAlivePlayers()) do
        if use.damageDealt[p] then
          room:addPlayerMark(p, "@tj281__xiaoxi_maxcards", 1)
          if room.current == p then
            -- hurt during his own turn: lasts until the end of his NEXT turn
            room:setPlayerMark(p, "tj281__xiaoxi_keep", p:getMark("@tj281__xiaoxi_maxcards"))
          end
        end
      end
    end
  end,
})

xiaoxi:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(xiaoxi.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj281__xiaoxi") > 0 and data.card.is_damage_card then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[xiaoxi.name] = true
    end
    if data.card.type == Card.TypeEquip then
      room:setPlayerMark(player, "@@tj281__xiaoxi", 1)
    else
      room:setPlayerMark(player, "@@tj281__xiaoxi", 0)
    end
  end,
})

-- the hand limit penalty ends at the end of the victim's next turn
xiaoxi:addEffect(fk.TurnEnd, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@tj281__xiaoxi_maxcards") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local keep = player:getMark("tj281__xiaoxi_keep")
    room:setPlayerMark(player, "tj281__xiaoxi_keep", 0)
    room:setPlayerMark(player, "@tj281__xiaoxi_maxcards", keep)
  end,
}, { is_delay_effect = true })

xiaoxi:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@tj281__xiaoxi_distance")
  end,
})

xiaoxi:addEffect("maxcards", {
  correct_func = function(self, player)
    return -player:getMark("@tj281__xiaoxi_maxcards")
  end,
})

xiaoxi:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@@tj281__xiaoxi", 0)
end)

-- AI：摸牌总是要；然后用最不值钱的一张牌当【出其不意】打收益最高的敌人（按 1 点伤害估算）。
xiaoxi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
xiaoxi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    ai:selectCard(id, true)
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
        end) - ai:getCardValue(id, "keep_value") / 10
        if v > best_val then best, best_val = p, v end
      end
    end
    ai:selectCard(id, false)
    if best then return { { id }, { best } }, best_val end
  end,
})

return xiaoxi
