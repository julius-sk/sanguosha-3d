-- General: 谋司马懿 (tj003__mousimayi)
-- Skill: 反馈 (tj003__fankui)
-- adapted from standard_ex/pkg/general/skills/fankui.lua

local fankui = fk.CreateSkill{
  name = "tj003__fankui",
}

Fk:loadTranslationTable{
  ["tj003__fankui"] = "反馈",
  [":tj003__fankui"] = "当你受到1点伤害后，你可以进行判定，若结果为♥，你获得一名其他角色的一张牌；否则你获得伤害来源的一张牌。",

  ["#tj003__fankui-choose"] = "反馈：获得一名其他角色的一张牌",
}

fankui:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fankui.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = fankui.name,
      pattern = ".|.|heart",
    }
    room:judge(judge)
    if player.dead then return end
    local to
    if judge.card and judge.card.suit == Card.Heart then
      local targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = fankui.name,
        prompt = "#tj003__fankui-choose",
        cancelable = false,
      })
      to = tos[1] or targets[1]
    else
      to = data.from
      if not to or to.dead or to:isNude() then return end
      if to == player and #player:getCardIds("e") == 0 then return end
    end
    room:doIndicate(player, { to })
    local id = room:askToChooseCard(player, {
      target = to,
      flag = to == player and "e" or "he",
      skill_name = fankui.name,
    })
    if id then
      room:obtainCard(player, id, false, fk.ReasonPrey, player, fankui.name)
    end
  end,
})

-- 来源是有牌的队友时不发动（大概率拿队友的牌）；其余情况发动（♥ 时可改拿敌人）
fankui:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local from = ai.room.logic:getCurrentEvent().data.from
    return not (from and from ~= ai.player and ai:isFriend(from) and not from:isNude())
  end,
})
fankui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    return { best or targets[1] }, 1
  end,
})

return fankui
