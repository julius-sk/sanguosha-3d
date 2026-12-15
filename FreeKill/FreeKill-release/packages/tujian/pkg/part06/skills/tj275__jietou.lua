-- General: tj275__weiyanliangwenchou (威颜良&文丑)  Skill: tj275__jietou (接头)
-- original
local jietou = fk.CreateSkill{
  name = "tj275__jietou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj275__jietou"] = "接头",
  [":tj275__jietou"] = "限定技，当你进入濒死时，你将武将牌改为颜良或文丑，然后回复体力至你剩余手牌数（至少为1).",

  ["#tj275__jietou-invoke"] = "接头：是否将武将牌改为颜良或文丑，然后将体力回复至手牌数（至少为1）？",
  ["#tj275__jietou-choice"] = "接头：选择要变更的武将",
}

-- generals of this package: 颜良 (tj277) and 文丑 (tj276)
local candidates = { "tj277__yanliang", "tj276__wenchou" }

jietou:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jietou.name) and
      player:usedSkillTimes(jietou.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jietou.name,
      prompt = "#tj275__jietou-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local generals = table.filter(candidates, function(name)
      return Fk.generals[name] ~= nil
    end)
    if #generals > 0 then
      local general = generals[1]
      if #generals > 1 then
        local chosen = room:askToChooseGeneral(player, {
          generals = generals,
          n = 1,
          no_convert = true,
          prompt = "#tj275__jietou-choice",
        })
        if type(chosen) == "table" then chosen = chosen[1] end
        if chosen and Fk.generals[chosen] then
          general = chosen
        end
      end
      room:changeHero(player, general, false, false, true)
    end
    if player.dead then return end
    local n = math.min(math.max(player:getHandcardNum(), 1), player.maxHp)
    if player.hp < n then
      room:recover{
        who = player,
        num = n - player.hp,
        recoverBy = player,
        skillName = jietou.name,
      }
    end
  end,
})

-- AI: a last-ditch save (heals up to the hand size); skip only when own peaches/wine already save us
-- and the heal would be no bigger (hand of at most 1 card)
jietou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local saves = #table.filter(player:getCardIds("h"), function(id)
      local name = Fk:getCardById(id).trueName
      return name == "peach" or name == "analeptic"
    end)
    return player.hp + saves < 1 or player:getHandcardNum() >= 2
  end,
})

return jietou
