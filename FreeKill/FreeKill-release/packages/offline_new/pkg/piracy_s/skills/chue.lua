
local chue = fk.CreateSkill {
  name = "ofl__chue",
}

Fk:loadTranslationTable{
  ["ofl__chue"] = "除恶",
  [":ofl__chue"] = "每回合结束时，若你受到过伤害，你可以视为使用一张【杀】。" ..
  "当你使用【杀】指定目标时，你可以失去1点体力，额外指定至多X个目标且此【杀】伤害+1（X为你的体力值）。",

  ["#ofl__chue-slash"] = "除恶：你可以视为使用一张【杀】",
  ["#ofl__chue-invoke"] = "除恶：你可以失去1点体力，此【杀】额外指定至多体力值个目标且伤害+1",
  ["#ofl__chue-choose"] = "除恶：你可以为此%arg额外指定至多%arg2个目标",
}

chue:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chue.name) and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.to == player
      end, Player.HistoryGame) > 0 and
      player:canUse(Fk:cloneCard("slash"), { bypass_times = true })
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = chue.name,
      prompt = "#ofl__chue-slash",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

chue:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chue.name) and
      data.card.trueName == "slash" and data.firstTarget and player.hp > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = chue.name,
      prompt = "#ofl__chue-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, chue.name)
    if not player.dead and player.hp > 0 then
      local targets = data:getExtraTargets({ bypass_times = true })
      if #targets > 0 then
        targets = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = player.hp,
          prompt = "#ofl__chue-choose:::"..data.card:toLogString()..":".. player.hp,
          skill_name = chue.name,
        })
        if #targets > 0 then
          for _, p in ipairs(targets) do
            data:addTarget(p)
          end
        end
      end
    end
    data.use.additionalDamage = (data.use.additionalDamage or 0) + 1
  end,
})

return chue
