-- General: tj091__chenlin (陈琳)  Skill: tj091__zhuanwen (撰文)
-- adapted from tenyear/pkg/tenyear_mou/skills/zhuanwen.lua (GPL-3.0)
local zhuanwen = fk.CreateSkill {
  name = "tj091__zhuanwen",
}

Fk:loadTranslationTable{
  ["tj091__zhuanwen"] = "撰文",
  [":tj091__zhuanwen"] = "结束阶段，你可以选择一名其他角色，展示牌堆顶的X张牌（X为其手牌数，至多为5）并选择一项：1.对其使用其中的伤害牌；2.令其获得其中的非伤害牌。",

  ["#tj091__zhuanwen-choose"] = "撰文：你可以选择一名其他角色，展示牌堆顶其手牌数张牌（至多5张）",
  ["#tj091__zhuanwen-choice"] = "撰文：选择对 %dest 执行的一项",
  ["tj091__zhuanwen1"] = "对其依次使用其中的伤害牌",
  ["tj091__zhuanwen2"] = "令其获得其中的非伤害牌",
}

zhuanwen:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuanwen.name) and player.phase == Player.Finish and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj091__zhuanwen-choose",
      skill_name = zhuanwen.name,
      cancelable = true,
    })
    if tos and #tos > 0 then
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  -- also called directly by tj091__yaozuo with a prepared cost data {tos = {to}}
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = (event:getCostData(self) or {}).tos[1]
    if to == nil or to.dead or player.dead then return end
    local n = math.min(to:getHandcardNum(), 5)
    if n == 0 then return end
    local cards = room:getNCards(n)
    room:turnOverCardsFromDrawPile(player, cards, zhuanwen.name)

    local choice = room:askToChoice(player, {
      choices = {"tj091__zhuanwen1", "tj091__zhuanwen2"},
      skill_name = zhuanwen.name,
      prompt = "#tj091__zhuanwen-choice::"..to.id,
    })
    if choice ~= "tj091__zhuanwen2" then
      for _, id in ipairs(cards) do
        if player.dead or to.dead then break end
        local card = Fk:getCardById(id)
        if card.is_damage_card and room:getCardArea(id) == Card.Processing and
          not player:prohibitUse(card) and not player:isProhibited(to, card) then
          room:delay(800)
          room:useCard({
            from = player,
            tos = {to},
            card = card,
            extraUse = true,
          })
        end
      end
    else
      local get = table.filter(cards, function (id)
        return not Fk:getCardById(id).is_damage_card
      end)
      if #get > 0 and not to.dead then
        room:moveCardTo(get, Card.PlayerHand, to, fk.ReasonJustMove, zhuanwen.name, nil, true, to)
      end
    end
    -- the rule text does not return the rest to the pile: they are discarded
    room:cleanProcessingArea(cards, zhuanwen.name)
  end,
})

-- AI：选手牌最多的敌人（对其使用亮出的伤害牌）；没有就选手牌最多的队友（令其获得非伤害牌）。
-- 选项：目标是敌人用伤害牌，否则令其获得非伤害牌。
zhuanwen:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_s = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local s = math.min(p:getHandcardNum(), 5)
      if ai:isEnemy(p) then s = s + 10 elseif not ai:isFriend(p) then s = 0 end
      if s > best_s then best, best_s = p, s end
    end
    return best and { best } or {}, best_s
  end,
})

zhuanwen:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split("::")[2] or "") or 0)
    if to and ai:isEnemy(to) then return { "tj091__zhuanwen1" }, 1 end
    return { "tj091__zhuanwen2" }, 1
  end,
})

return zhuanwen
