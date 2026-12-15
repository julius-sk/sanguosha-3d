-- General: 神钟会 (tj372__shenzhonghui) / Skill: 凛界 (tj372__linjie)
-- adapted from tenyear/pkg/tenyear_sp/skills/linjiez.lua (FreeKill community package, GPL-3.0)
local tj372__linjie = fk.CreateSkill {
  name = "tj372__linjie",
}

Fk:loadTranslationTable{
  ["tj372__linjie"] = "凛界",
  [":tj372__linjie"] = "每轮开始时，你可对一名没有“凛”标记的角色造成1点伤害，然后令其获得1枚“凛”。有“凛”的其他角色受到伤害后，随机弃置一张手牌。若其因此弃置了最后一张手牌，你对其造成1点伤害并移除所有“凛”。",

  ["@tj372__lin"] = "凛",
  ["#tj372__linjie-choose"] = "凛界：你可以对一名没有“凛”的角色造成伤害，并令其获得一枚“凛”",

}

tj372__linjie:addEffect(fk.RoundStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj372__linjie.name) and
      table.find(player.room.alive_players, function(p)
        return p:getMark("@tj372__lin") == 0
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p:getMark("@tj372__lin") == 0
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = tj372__linjie.name,
      prompt = "#tj372__linjie-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = tj372__linjie.name,
    }
    if not to.dead then
      room:addPlayerMark(to, "@tj372__lin", 1)
    end
  end,
})

tj372__linjie:addEffect(fk.Damaged, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target ~= player and player:hasSkill(tj372__linjie.name) and
      target:getMark("@tj372__lin") > 0 and not target:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, {tos = {target}})
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(target:getCardIds("h"), function (id)
      return not target:prohibitDiscard(id)
    end)
    if #cards > 0 then
      local yes = #cards == 1 and target:getHandcardNum() == 1
      room:throwCard(room:tableRandomPick(cards), tj372__linjie.name, target, target)
      if yes and not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = 1,
          skillName = tj372__linjie.name,
        }
        room:setPlayerMark(target, "@tj372__lin", 0)
      end
    end
  end,
})

-- AI: round start, damage the enemy where 1 damage is worth the most (skip if nobody is worth it)
tj372__linjie:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      cancelable = true,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
      end,
    }
  end,
})

return tj372__linjie
