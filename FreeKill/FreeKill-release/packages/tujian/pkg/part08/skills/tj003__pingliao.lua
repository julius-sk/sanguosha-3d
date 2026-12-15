-- General: 谋司马懿 (tj003__mousimayi)
-- Skill: 平辽 (tj003__pingliao)
-- adapted from tenyear/pkg/tenyear_mou/skills/pingliao.lua

local tj003__pingliao = fk.CreateSkill {
  name = "tj003__pingliao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj003__pingliao"] = "平辽",
  [":tj003__pingliao"] = "锁定技，当你使用【杀】指定目标时，不公开指定的目标，且你攻击范围内的所有其他角色可以依次打出一张基本牌。若：此【杀】的目标角色未打出基本牌，其本回合不能使用或打出手牌；有不为此【杀】目标的角色打出红色基本牌，你摸两张牌且本阶段使用【杀】的次数上限+1。",

  ["#tj003__pingliao-ask"] = "平辽：%src 使用了一张【杀】，你可以打出一张基本牌",
  ["@@tj003__pingliao-turn"] = "平辽",

}

tj003__pingliao:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ==  player and player:hasSkill(tj003__pingliao.name) and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(), function (p)
      return p ~= player and player:inMyAttackRange(p)
    end)
    room:doIndicate(player, targets)
    local tos = data.tos
    local drawcard = false
    local targets2 = {}
    for _, p in ipairs(targets) do
      local respond = room:askToResponse(p, {
        skill_name = tj003__pingliao.name,
        pattern = ".|.|.|.|.|basic",
        prompt = "#tj003__pingliao-ask:" .. player.id,
        cancelable = true,
      })
      if respond then
        room:responseCard(respond)
        if not table.contains(tos, p) and respond.card.color == Card.Red then
          drawcard = true
        end
      end
      if not (respond and not respond.nullified) and table.contains(tos, p) then
        table.insert(targets2, p)
      end
    end
    for _, p in ipairs(targets2) do
      room:setPlayerMark(p, "@@tj003__pingliao-turn", 1)
    end
    if player.dead then return false end
    if drawcard then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase")
      player:drawCards(2, tj003__pingliao.name)
    end
  end,
})

tj003__pingliao:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj003__pingliao.name) and data.card.trueName == "slash"
  end,
  on_refresh = function (self, event, target, player, data)
    data.noIndicate = true
  end,
})

tj003__pingliao:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:getMark("@@tj003__pingliao-turn") > 0 then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and table.every(subcards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
  prohibit_response = function(self, player, card)
    if player:getMark("@@tj003__pingliao-turn") > 0 then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and table.every(subcards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
})

return tj003__pingliao
