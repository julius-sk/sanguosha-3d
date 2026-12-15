-- General: 董白 (tj312__dongbai) / Skill: 连诛 (tj312__lianzhu)
-- adapted from jsrg/pkg/beginning/skills/shichong.lua (FreeKill community package, GPL-3.0)
local tj312__lianzhu = fk.CreateSkill {
  name = "tj312__lianzhu",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj312__lianzhu"] = "连诛",
  [":tj312__lianzhu"] = "转换技，当你使用牌指定其他角色为唯一目标后，①你可以获得目标角色一张手牌。②目标角色可以交给你一张手牌，否则你可以交给其一张手牌且使此技能本回合失效。",

  ["#tj312__lianzhu-invoke"] = "连诛：你可以获得 %dest 一张手牌",
  ["#tj312__lianzhu-back"] = "连诛：%dest 未交给你牌，你可以交给其一张手牌，然后此技能本回合失效",
  ["#tj312__lianzhu-give"] = "连诛：你可以交给 %src 一张手牌",
}

tj312__lianzhu:addEffect(fk.TargetSpecified, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj312__lianzhu.name) and data:isOnlyTarget(data.to) and
      data.to ~= player and not data.to.dead and
      (player:getSwitchSkillState(tj312__lianzhu.name, false) == fk.SwitchYin or not data.to:isKongcheng())
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(tj312__lianzhu.name, false) == fk.SwitchYang then
      if room:askToSkillInvoke(player, {
        skill_name = tj312__lianzhu.name,
        prompt = "#tj312__lianzhu-invoke::" .. data.to.id,
      }) then
        event:setCostData(self, {tos = {data.to}})
        return true
      end
    else
      local card = room:askToCards(data.to, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj312__lianzhu.name,
        cancelable = true,
        prompt = "#tj312__lianzhu-give:"..player.id
      })
      if #card > 0 then
        event:setCostData(self, {tos = {data.to}, cards = card})
        return true
      end
      if player:isKongcheng() then return false end
      card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj312__lianzhu.name,
        cancelable = true,
        prompt = "#tj312__lianzhu-back::"..data.to.id
      })
      if #card > 0 then
        event:setCostData(self, {tos = {data.to}, cards = card, back = true})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(tj312__lianzhu.name, true) == fk.SwitchYang then
      local card = room:askToChooseCard(player, {
        target = data.to,
        flag = "h",
        skill_name = tj312__lianzhu.name,
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, tj312__lianzhu.name, nil, false, player)
    elseif event:getCostData(self).back then
      room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, data.to, fk.ReasonGive, tj312__lianzhu.name, nil, false, player)
      if not player.dead then
        room:invalidateSkill(player, tj312__lianzhu.name, "-turn")
      end
    else
      room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, player, fk.ReasonGive, tj312__lianzhu.name, nil, false, data.to)
    end
  end,
})

-- AI (batch3): ① take a hand card only from enemies; ② as the target, give the cheapest card only to a friend;
-- never pay a card back (that would also disable the skill).
tj312__lianzhu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or -1)
    return to ~= nil and ai:isEnemy(to)
  end,
})
tj312__lianzhu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    if not prompt:startsWith("#tj312__lianzhu-give") then return {}, 0 end
    local src = ai.room:getPlayerById(tonumber(prompt:split(":")[2]) or -1)
    if not (src and ai:isFriend(src)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj312__lianzhu
