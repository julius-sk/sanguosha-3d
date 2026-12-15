-- General: tj363__huangfusong (皇甫嵩)  Skill: tj363__shice (势策)
-- adapted from offline_new/pkg/piracy_e/skills/shice.lua (GPL-3.0)
local shice = fk.CreateSkill {
  name = "tj363__shice",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj363__shice"] = "势策",
  [":tj363__shice"] = "转换技，①当你受到属性伤害时，若你的技能数不大于伤害来源，你可以防止此伤害并视为使用一张【火攻】，若此【火攻】造成伤害，你摸X张牌；②当你不因此技能使用牌指定唯一目标后，你可以令其弃置装备区任意张牌，然后此牌额外结算X次（X为被指定目标装备区的牌数与你们的技能数差之和）。",

  ["#tj363__shice-yang"] = "势策：你可以防止你受到的伤害，然后视为使用一张【火攻】",
  ["#tj363__shice-yin"] = "势策：是否令 %dest 弃置任意张装备并使%arg额外结算？",
  ["#tj363__shice-fire_attack"] = "势策：你可以视为使用一张【火攻】",
  ["#tj363__shice-discard"] = "势策：弃置任意张装备，此%arg将额外结算你装备区牌数的次数！",

}

-- X = number of cards in the target's equip area + difference between your skill counts
local function getX(player, to)
  return #to:getCardIds("e") + math.abs(#player:getSkillNameList() - #to:getSkillNameList())
end

shice:addEffect(fk.DamageInflicted, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shice.name) and
      player:getSwitchSkillState(shice.name, false) == fk.SwitchYang and
      data.damageType ~= fk.NormalDamage and data.from and
      #player:getSkillNameList() <= #data.from:getSkillNameList()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shice.name,
      prompt = "#tj363__shice-yang",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    if player.dead then return end
    local use = room:askToUseVirtualCard(player, {
      name = "fire_attack",
      skill_name = shice.name,
      prompt = "#tj363__shice-fire_attack",
      cancelable = false,
    })
    if use and use.damageDealt and not player.dead then
      local to = use.tos and use.tos[1]
      if to then
        local x = getX(player, to)
        if x > 0 then
          player:drawCards(x, shice.name)
        end
      end
    end
  end,
})

shice:addEffect(fk.TargetSpecified, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shice.name) and
      player:getSwitchSkillState(shice.name, false) == fk.SwitchYin and
      data:isOnlyTarget(data.to) and not table.contains(data.card.skillNames, shice.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = shice.name,
      prompt = "#tj363__shice-yin::"..data.to.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not data.to.dead and #data.to:getCardIds("e") > 0 then
      room:askToDiscard(data.to, {
        min_num = 1,
        max_num = #data.to:getCardIds("e"),
        include_equip = true,
        skill_name = shice.name,
        cancelable = true,
        pattern = ".|.|.|equip",
        prompt = "#tj363__shice-discard:::"..data.card:toLogString(),
      })
    end
    local n = getX(player, data.to)
    if n > 0 then
      data.use.additionalEffect = (data.use.additionalEffect or 0) + n
    end
  end,
})

-- AI：阳——防止伤害总发动，随后的视为【火攻】挑收益最高的目标；阴——对敌人用伤害牌/拆顺类、对队友用桃/酒/无中生有时发动。
-- 作为被指定的目标被要求弃装备时：来源是敌人就全弃（减少额外结算次数），否则不弃。
local helpful = { peach = true, analeptic = true, ex_nihilo = true }
shice:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt or prompt == "#tj363__shice-yang" then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split("::")[2]:split(":")[1]))
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = e and e.data.card
    if not (to and card) then return false end
    if ai:isEnemy(to) then
      return card.is_damage_card or card.trueName == "dismantlement" or card.trueName == "snatch"
    end
    return ai:isFriend(to) and helpful[card.trueName] == true
  end,
})

shice:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if e and e.data.from and ai:isEnemy(e.data.from) then
      return ai:getEnabledCards(), 1
    end
    return {}, 0
  end,
})

shice:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = self.skill_name
    local best, best_val = nil, -99999
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end) + (ai:isEnemy(p) and 50 or 0)
      if v > best_val then best, best_val = p, v end
    end
    if best then return { {}, { best } }, 1 end
  end,
})

return shice
