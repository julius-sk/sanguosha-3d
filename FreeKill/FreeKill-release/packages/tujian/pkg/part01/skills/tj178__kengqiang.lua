-- General: tj178__wenyuan (文鸳)  Skill: tj178__kengqiang (铿锵)
-- adapted from tenyear/pkg/tenyear_huicui/skills/kengqiang.lua (GPL-3.0)
local kengqiang = fk.CreateSkill {
  name = "tj178__kengqiang",
}

Fk:loadTranslationTable{
  ["tj178__kengqiang"] = "铿锵",
  [":tj178__kengqiang"] = "每回合限一次，当你使用伤害牌时，你可以选择一项：1.摸X张牌（X为你的体力上限）；2.令此牌伤害+1，若此牌造成伤害，你获得之。背水：失去一点体力。",

  ["#tj178__kengqiang-choice"] = "铿锵：你可以选择一项（背水：失去1点体力，依次执行两项）",
  ["tj178__kengqiang1"] = "摸体力上限张牌",
  ["tj178__kengqiang2"] = "此牌伤害+1，若造成伤害则获得之",
  ["tj178__kengqiang_beishui"] = "背水：失去1点体力，执行两项",
}

kengqiang:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(kengqiang.name) and data.card.is_damage_card then
      -- tj178__shangjue raises the limit to twice per turn
      local limit = player:getMark("tj178__kengqiang_twice") > 0 and 2 or 1
      return player:usedSkillTimes(kengqiang.name, Player.HistoryTurn) < limit
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = {"tj178__kengqiang1", "tj178__kengqiang2", "tj178__kengqiang_beishui", "Cancel"},
      skill_name = kengqiang.name,
      prompt = "#tj178__kengqiang-choice",
    })
    if choice and choice ~= "" and choice ~= "Cancel" then
      event:setCostData(self, {choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "tj178__kengqiang_beishui" then
      room:loseHp(player, 1, kengqiang.name)
      if player.dead then return end
    end
    if choice ~= "tj178__kengqiang2" then
      player:drawCards(player.maxHp, kengqiang.name)
    end
    if choice ~= "tj178__kengqiang1" then
      data.additionalDamage = (data.additionalDamage or 0) + 1
      data.extra_data = data.extra_data or {}
      data.extra_data.tj178__kengqiang = player.id
    end
  end,
})

-- obtain the card after settlement if it dealt damage
kengqiang:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.extra_data and
      data.extra_data.tj178__kengqiang == player.id and data.damageDealt and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, kengqiang.name)
  end,
})

-- AI: always take something. Against enemies only: 背水 when hp >= 3, +1 damage when a target is low on hp,
-- otherwise draw. Cards that also hit friends (AOE) just draw.
kengqiang:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local tos = e and e.data.tos or {}
    local hostile = #tos > 0 and table.every(tos, function(p) return ai:isEnemy(p) end)
    local pick = "tj178__kengqiang1"
    if hostile then
      if player.hp >= 3 then
        pick = "tj178__kengqiang_beishui"
      elseif table.find(tos, function(p) return p.hp <= 2 end) then
        pick = "tj178__kengqiang2"
      end
    end
    if not table.contains(choices, pick) then pick = choices[1] end
    return { pick }, 1
  end,
})

return kengqiang
