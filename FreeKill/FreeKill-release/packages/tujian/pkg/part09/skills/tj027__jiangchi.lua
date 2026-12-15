-- General: 威曹彰 (tj027__weicaozhang) / Skill: 将驰
-- original (combo bookkeeping modelled on tenyear/pkg/tenyear_wei/skills/jizhan.lua)
local jiangchi = fk.CreateSkill {
  name = "tj027__jiangchi",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj027__jiangchi"] = "将驰",
  [":tj027__jiangchi"] = "连招技，（字母牌+单目标牌），你可以将手牌调整至体力上限或将当前体力值调整至手牌数，然后可以将一张手牌当一张无距离次数限制的任意一种【杀】使用。",

  ["tj027__jiangchi_hand"] = "将手牌数调整至体力上限",
  ["tj027__jiangchi_hp"] = "将体力值调整至手牌数",
  ["#tj027__jiangchi-invoke"] = "将驰：你可以调整手牌数或体力值，然后可以将一张手牌当任意【杀】使用",
  ["#tj027__jiangchi-slash"] = "将驰：你可以将一张手牌当任意一种【杀】使用（无距离次数限制）",
  ["@@tj027__jiangchi"] = "将驰 +单目标牌",
}

-- "letter card": a card whose number is A, J, Q or K
local function isLetterCard(card)
  return card.number == 1 or card.number > 10
end

jiangchi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiangchi.name) and
      (data.extra_data or {}).combo_skill and data.extra_data.combo_skill[jiangchi.name]
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "tj027__jiangchi_hand", "tj027__jiangchi_hp", "Cancel" }
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = jiangchi.name,
      prompt = "#tj027__jiangchi-invoke",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "tj027__jiangchi_hand" then
      local n = player.maxHp - player:getHandcardNum()
      if n > 0 then
        player:drawCards(n, jiangchi.name)
      elseif n < 0 then
        room:askToDiscard(player, {
          min_num = -n,
          max_num = -n,
          include_equip = false,
          skill_name = jiangchi.name,
          cancelable = false,
        })
      end
    else
      local n = math.min(player:getHandcardNum(), player.maxHp) - player.hp
      if n > 0 then
        room:recover{
          who = player,
          num = n,
          recoverBy = player,
          skillName = jiangchi.name,
        }
      elseif n < 0 then
        room:loseHp(player, -n, jiangchi.name)
      end
    end
    if player.dead or player:isKongcheng() then return end
    local names = table.filter(Fk:getAllCardNames("b"), function(name)
      return Fk:cloneCard(name).trueName == "slash"
    end)
    room:askToUseVirtualCard(player, {
      name = names,
      skill_name = jiangchi.name,
      prompt = "#tj027__jiangchi-slash",
      cancelable = true,
      card_filter = {
        n = 1,
        cards = player:getCardIds("h"),
      },
      extra_data = {
        bypass_times = true,
        bypass_distances = true,
        extraUse = true,
      },
    })
  end,
})

jiangchi:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(jiangchi.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj027__jiangchi") > 0 and #data.tos == 1 then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[jiangchi.name] = true
    end
    if isLetterCard(data.card) then
      room:setPlayerMark(player, "@@tj027__jiangchi", 1)
    else
      room:setPlayerMark(player, "@@tj027__jiangchi", 0)
    end
  end,
})

jiangchi:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@@tj027__jiangchi", 0)
end)

-- AI：调手牌（摸牌约 60/张，弃牌 -60/张）或调体力（回复约 200/点，失去 -200/点）取较优；
-- 再算上后续免费【杀】约 +100，总收益不为正就不发动
jiangchi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local p = ai.player
    local hand = p.maxHp - p:getHandcardNum()
    local hp = math.min(p:getHandcardNum(), p.maxHp) - p.hp
    local vh, vp = hand * 60, hp > 0 and hp * 200 or hp * 250
    if p.maxHp <= 0 then vh = -999 end
    if vh >= vp and vh + 100 > 0 then return { "tj027__jiangchi_hand" }, 1 end
    if vp > vh and vp + 100 > 0 and p.hp + hp > 0 then return { "tj027__jiangchi_hp" }, 1 end
    return { "Cancel" }, 0
  end,
})
-- 后续的视为【杀】：最不值钱的手牌，三种【杀】对每个可选目标算收益取最高
jiangchi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local hand = ai.player:getCardIds("h")
    if #hand == 0 then return nil end
    ai:sortCards(hand, "keep_value")
    local id = hand[1]
    local best, best_v = nil, 0
    for _, name in ipairs({ "slash", "fire__slash", "thunder__slash" }) do
      if Fk.all_card_types[name] then
        local card = Fk:cloneCard(name)
        card.skillName = self.skill_name
        card:addSubcard(id)
        for _, p in ipairs(card:getAvailableTargets(ai.player, ai.data[4] or {})) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = { p }, card = card }
          end)
          if v > best_v then best, best_v = { { id }, { p }, name }, v end
        end
      end
    end
    return best, best_v
  end,
})

return jiangchi
