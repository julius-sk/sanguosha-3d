
local fuqin = fk.CreateSkill {
  name = "fuqin",
  tags = { Skill.Quest },
  related_skills = { "ty_ex__fencheng", "yansha" },
}

Fk:loadTranslationTable{
  ["fuqin"] = "覆秦",
  [":fuqin"] = "使命技，出牌阶段开始时，你可以摸X张牌并令此阶段前X张牌无次数限制（X为场上和弃牌堆中K点的牌数+1）。<br>"..
  "⬤　成功：有角色死亡后，你获得〖焚城〗和〖宴杀〗。若伤害来源不为你，此技能不会失效。",

  ["#fuqin-invoke"] = "覆秦：你可以摸牌并令使用牌无次数限制",
  ["@fuqin-phase"] = "覆秦",
}

fuqin:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fuqin.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = fuqin.name,
      prompt = "#fuqin-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 1
    for _, p in ipairs(room.alive_players) do
      for _, id in ipairs(p:getCardIds("ej")) do
        if Fk:getCardById(id).number == 13 then
          n = n + 1
        end
      end
    end
    for _, id in ipairs(room.discard_pile) do
      if Fk:getCardById(id).number == 13 then
        n = n + 1
      end
    end
    room:setPlayerMark(player, "@fuqin-phase", n)
    player:drawCards(n, fuqin.name)
  end,
})

fuqin:addEffect(fk.Deathed, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(fuqin.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:updateQuestSkillState(player, fuqin.name, false)
    if data.damage and data.damage.from == player then
      room:invalidateSkill(player, fuqin.name)
    end
    room:handleAddLoseSkills(player, "ty_ex__fencheng|yansha")
  end,
})

fuqin:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@fuqin-phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@fuqin-phase", 1)
    data.extraUse = true
  end,
})

fuqin:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and player:getMark("@fuqin-phase") > 0
  end,
})

return fuqin
