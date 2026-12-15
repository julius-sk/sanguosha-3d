-- General: 谋庞德 (tj281__moupangde) / Skill: 猛进 (tj281__mengjin)
-- original (trigger skeleton after shzl/pkg/fire/skills/mengjin.lua, GPL-3.0)
local mengjin = fk.CreateSkill {
  name = "tj281__mengjin",
}

Fk:loadTranslationTable{
  ["tj281__mengjin"] = "猛进",
  [":tj281__mengjin"] = "当你使用【杀】指定目标后，你可以获得其一张牌并展示之，若展示的牌为基本牌，其获得此【杀】；若展示的牌不为基本牌，其不能使用【闪】且你本回合可额外使用一张【杀】。",

  ["#tj281__mengjin-invoke"] = "猛进：你可以获得 %dest 一张牌并展示之",
  ["@tj281__mengjin-turn"] = "猛进 杀+",
}

mengjin:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mengjin.name) and
      data.card.trueName == "slash" and not data.to.dead and not data.to:isNude() and data.to ~= player
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = mengjin.name,
      prompt = "#tj281__mengjin-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = {data.to} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local id = room:askToChooseCard(player, {
      target = to,
      skill_name = mengjin.name,
      flag = "he",
    })
    room:obtainCard(player, id, false, fk.ReasonPrey, player, mengjin.name)
    if player.dead then return end
    if table.contains(player:getCardIds("h"), id) then
      player:showCards({id})
    end
    if Fk:getCardById(id).type == Card.TypeBasic then
      -- the target obtains this slash
      if not to.dead and #Card:getIdList(data.card) > 0 and room:getCardArea(data.card) == Card.Processing then
        room:obtainCard(to, data.card, true, fk.ReasonJustMove, to, mengjin.name)
      end
    else
      -- the target cannot use jink against this slash; one more slash this turn
      data:setDisresponsive(to)
      if not player.dead then
        room:addPlayerMark(player, "@tj281__mengjin-turn", 1)
      end
    end
  end,
})

mengjin:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and player:getMark("@tj281__mengjin-turn") > 0 and
      scope == Player.HistoryPhase then
      return player:getMark("@tj281__mengjin-turn")
    end
  end,
})

-- AI：杀敌人时总是发动（拿一张牌，最坏是对方拿走这张杀）。
mengjin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return mengjin
