-- General: 吴范 (tj259__wufan) / Skill: 预言
-- adapted from tenyear/pkg/tenyear_huicui/skills/yuyan.lua
local yuyan = fk.CreateSkill {
  name = "tj259__yuyan",
  related_skills = { "tj259__fenyin" },
}

Fk:loadTranslationTable{
  ["tj259__yuyan"] = "预言",
  [":tj259__yuyan"] = "每轮开始时，你选择一名角色。当其进入濒死状态后，若其是本轮游戏中第一个进入濒死状态的角色，你获得技能“奋音”。当其造成伤害后，若其是本轮游戏中第一个造成伤害的角色，你摸两张牌。",

  ["#tj259__yuyan-choose"] = "预言：选择一名角色，若其是本轮第一个进入濒死状态或造成伤害的角色，你获得效果",
  ["@@tj259__yuyan-round"] = "预言",

}

yuyan:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuyan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj259__yuyan-choose",
      skill_name = yuyan.name,
      cancelable = false,
      no_indicate = true,
    })[1]
    room:setPlayerMark(player, "tj259__yuyan-round", to.id)
  end,
})

yuyan:addEffect(fk.EnterDying, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("tj259__yuyan-round") ~= 0 and player:getMark("tj259__yuyan_dying-round") == 0 then
      player.room:setPlayerMark(player, "tj259__yuyan_dying-round", 1)
      if player:getMark("tj259__yuyan-round") == target.id and not player:hasSkill("tj259__fenyin", true) then
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room.logic:getCurrentEvent():findParent(GameEvent.Dying, true):addCleaner(function()
      room:handleAddLoseSkills(player, "tj259__fenyin")
    end)
  end,
})

yuyan:addEffect(fk.Damage, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("tj259__yuyan-round") ~= 0 and player:getMark("tj259__yuyan_damage-round") == 0 and target then
      player.room:setPlayerMark(player, "tj259__yuyan_damage-round", 1)
      if player:getMark("tj259__yuyan-round") == target.id then
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, yuyan.name)
  end,
})

-- AI: bet on the friend most likely to deal the first damage of the round: the one with the most hand cards
-- (myself included). The choice is mandatory.
yuyan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local pick
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not pick or p:getHandcardNum() > pick:getHandcardNum()) then pick = p end
    end
    return { pick or targets[1] }, 1
  end,
})

return yuyan
