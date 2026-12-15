-- General: 武关羽 (tj096__wuguanyu)
-- Skill: 武佑 (tj096__wuyou) -- the part attached to other characters
-- adapted from tenyear/pkg/tenyear_sp/skills/wuyou_active.lua (GPL-3.0)
local wuyou_active = fk.CreateSkill {
  name = "tj096__wuyou&",
}

Fk:loadTranslationTable{
  ["tj096__wuyou&"] = "武佑",
  [":tj096__wuyou&"] = "出牌阶段限一次，你可以交给武关羽一张手牌，其可以从五个随机非装备牌名中选择一个并交给你一张手牌，"..
  "此牌视为其选择的牌名且无距离次数限制。",

  ["#tj096__wuyou&"] = "武佑：将一张手牌交给拥有“武佑”的角色，其可以从五个随机牌名中选择，令一张牌视为声明的牌并交给你",
}

wuyou_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj096__wuyou&",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p ~= player and p:hasSkill("tj096__wuyou") and not table.contains(player:getTableMark("tj096__wuyou-phase"), p.id)
    end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj096__wuyou") and
      not table.contains(player:getTableMark("tj096__wuyou-phase"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:notifySkillInvoked(target, "tj096__wuyou", "support")
    room:addTableMarkIfNeed(player, "tj096__wuyou-phase", target.id)
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, "tj096__wuyou", nil, false, player)
    if player.dead or target.dead or target:isKongcheng() then return end
    local skill = Fk.skills["tj096__wuyou"]
    skill:onUse(room, {
      from = target,
      tos = { player },
    })
  end,
})

-- AI：拥有“武佑”的是友方才给（最不值钱的手牌），换回一张声明过的牌
wuyou_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      -- 武关羽声明牌名（tj096__wuyou_declare）时转交“武佑”自己的策略
      local name = ai.data[1] == "tj096__wuyou_declare" and "tj096__wuyou" or ai.data[1]
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, name)
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local to = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    if not to then return end
    local cards = ai.player:getCardIds("h")
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, { to } }, 30
  end,
})

return wuyou_active
