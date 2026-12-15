-- General: 界于吉 (tj284__jieyuji) / Skill: 千幻
-- 原创实现。判断：
--   * 「使用背置牌」：通过蛊惑使用的牌，或直接使用了一张背置的手牌；
--   * 阳：你选一名角色，由其选择你的一张手牌翻面（背置 <-> 明置）；
--   * 阴：获得一名其他角色区域内的一张牌（手牌或装备）并将其背置。
local qianhuan = fk.CreateSkill {
  name = "tj284__qianhuan",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj284__qianhuan"] = "千幻",
  [":tj284__qianhuan"] = "转换技，阳：当你使用背置牌时，你可以令一名角色将你的一张手牌翻面；阴：当你使用一张非背置牌时，你可以获得一名其他角色的牌并将此牌背置。",
  [":tj284__qianhuan_yang"] = "转换技，<font color=\"#E0DB2F\">阳：当你使用背置牌时，你可以令一名角色将你的一张手牌翻面；</font>阴：当你使用一张非背置牌时，你可以获得一名其他角色的牌并将此牌背置。",
  [":tj284__qianhuan_yin"] = "转换技，阳：当你使用背置牌时，你可以令一名角色将你的一张手牌翻面；<font color=\"#E0DB2F\">阴：当你使用一张非背置牌时，你可以获得一名其他角色的牌并将此牌背置。</font>",

  ["#tj284__qianhuan-yang"] = "千幻：你可以令一名角色将你的一张手牌翻面",
  ["#tj284__qianhuan-yin"] = "千幻：你可以获得一名其他角色的一张牌并将其背置",
  ["#tj284__qianhuan-flip"] = "千幻：将 %src 的一张手牌翻面",
}

local BACK = "@@tj331__anxian-inhand"

-- 记录这次使用的是不是背置牌（牌离开手牌后背置标记就没了，所以在使用前记下）
qianhuan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianhuan.name, true) and not data.card:isVirtual() and
      data.card:getMark(BACK) ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj284__back = true
  end,
})

qianhuan:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(qianhuan.name) then return false end
    local back = data.extra_data and data.extra_data.tj284__back
    if player:getSwitchSkillState(qianhuan.name, false) == fk.SwitchYang then
      return back and not player:isKongcheng()
    else
      return not back and table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local yang = player:getSwitchSkillState(qianhuan.name, false) == fk.SwitchYang
    local targets = yang and room.alive_players or
      table.filter(room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = qianhuan.name,
      prompt = yang and "#tj284__qianhuan-yang" or "#tj284__qianhuan-yin",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos, yang = yang })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    if dat.yang then
      if player:isKongcheng() then return end
      local id = room:askToChooseCard(to, {
        target = player,
        flag = "h",
        skill_name = qianhuan.name,
        prompt = "#tj284__qianhuan-flip:" .. player.id,
      })
      local card = Fk:getCardById(id)
      room:setCardMark(card, BACK, card:getMark(BACK) ~= 0 and 0 or 1)
    else
      if to:isNude() then return end
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = qianhuan.name,
      })
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, qianhuan.name, nil, false, player,
        { BACK, 1 })
    end
  end,
})

-- AI. Yang: let yourself flip one of your hand cards when most of them are face-up (back cards feed 蛊惑).
-- Yin: take a card from the enemy with the most cards (equipment first counts double).
qianhuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player = ai.player
    local targets = table.map(ai.data[4].targets, Util.Id2PlayerMapper)
    if player:getSwitchSkillState(self.skill_name, false) == fk.SwitchYang then
      local hand = player:getCardIds("h")
      local back = #table.filter(hand, function(id) return Fk:getCardById(id):getMark(BACK) ~= 0 end)
      if #hand - back > back and table.contains(targets, player) then return { player }, 1 end
      return {}, 0
    end
    local best, score = nil, 0
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then
        local s = #p:getCardIds("h") + 2 * #p:getCardIds("e")
        if s > score then best, score = p, s end
      end
    end
    if best then return { best }, score end
    return {}, 0
  end,
})

return qianhuan
