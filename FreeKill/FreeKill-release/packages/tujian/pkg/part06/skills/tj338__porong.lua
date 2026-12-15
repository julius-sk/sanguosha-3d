-- General: tj338__weizhangliao (威张辽)  Skill: tj338__porong (破戎)
-- adapted from tenyear/tenyear_wei/skills/porong.lua
-- Combo skill: the previous card you used was a damage card, and now you use a Slash.
local porong = fk.CreateSkill{
  name = "tj338__porong",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj338__porong"] = "破戎",
  [":tj338__porong"] = "连招技（伤害牌+【杀】），你可以获得目标角色与其的相邻角色的各一张手牌并令此【杀】额外对其结算一次。",

  ["@@tj338__porong"] = "破戎 +【杀】",
  ["#tj338__porong-invoke"] = "破戎：是否获得目标角色及其相邻角色各一张手牌，并令此【杀】额外结算一次？",
  ["#tj338__porong-prey"] = "破戎：获得 %dest 一张手牌",
}

porong:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(porong.name) and data.card.trueName == "slash" and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[porong.name]
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = porong.name,
      prompt = "#tj338__porong-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj338__porong", 0)
    data.additionalEffect = (data.additionalEffect or 0) + 1
    local targets = {}
    for _, p in ipairs(data.tos) do
      if p:getLastAlive() ~= player then
        table.insertIfNeed(targets, p:getLastAlive())
      end
      if p ~= player then
        table.insertIfNeed(targets, p)
      end
      if p:getNextAlive() ~= player then
        table.insertIfNeed(targets, p:getNextAlive())
      end
    end
    if #targets == 0 then return end
    room:doIndicate(player, targets)
    for _, p in ipairs(targets) do
      if player.dead then return end
      if not p:isKongcheng() and not p.dead then
        local card = room:askToChooseCard(player, {
          target = p,
          flag = "h",
          skill_name = porong.name,
          prompt = "#tj338__porong-prey::" .. p.id,
        })
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, porong.name, nil, false, player)
      end
    end
  end,
})

-- combo progress recording
porong:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(porong.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.card.is_damage_card then
      if player:getMark("@@tj338__porong") > 0 and data.card.trueName == "slash" then
        data.extra_data = data.extra_data or {}
        data.extra_data.combo_skill = data.extra_data.combo_skill or {}
        data.extra_data.combo_skill[porong.name] = true
      else
        room:setPlayerMark(player, "@@tj338__porong", 1)
      end
    else
      room:setPlayerMark(player, "@@tj338__porong", 0)
    end
  end,
})

-- AI: invoke when the slash targets enemies and the hand cards taken (target + neighbours) hurt enemies more than friends
porong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return false end
    local player, score, seen = ai.player, 0, {}
    local function count(p)
      if p == player or seen[p] or p:isKongcheng() then return end
      seen[p] = true
      if ai:isEnemy(p) then score = score + 1 elseif ai:isFriend(p) then score = score - 1 end
    end
    for _, p in ipairs(e.data.tos) do
      if ai:isEnemy(p) then score = score + 2 elseif ai:isFriend(p) then score = score - 2 end
      count(p:getLastAlive())
      count(p)
      count(p:getNextAlive())
    end
    return score > 0
  end,
})

porong:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj338__porong", 0)
end)

return porong
