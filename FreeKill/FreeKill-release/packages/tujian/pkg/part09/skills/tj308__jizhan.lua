-- General: 威马超 (tj308__weimachao) / Skill: 极斩
-- adapted from tenyear/pkg/tenyear_wei/skills/jizhan.lua
local jizhan = fk.CreateSkill {
  name = "tj308__jizhan",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj308__jizhan"] = "极斩",
  [":tj308__jizhan"] = "连招技（装备牌+黑色牌），你可以选择一项：1.弃置其他角色共计至多X张牌；2.对一名其他角色造成X点伤害，然后此技能本回合失效（X为本回合“极斩”发动次数）。",

  ["tj308__jizhan_discard"] = "弃置其他角色共计至多%arg张牌",
  ["tj308__jizhan_damage"] = "对一名其他角色造成%arg点伤害，然后此技能本回合失效",
  ["#tj308__jizhan-choose"] = "极斩：你可以依次选择角色，弃置该角色的牌（共计至多%arg张，还剩%arg2张）",
  ["#tj308__jizhan-discard"] = "极斩：弃置 %dest 至多%arg张牌",
  ["#tj308__jizhan-damage"] = "极斩：请选择一名其他角色，对其造成%arg点伤害",
  ["#tj308__jizhan-invoke"] = "极斩：是否发动“极斩”（弃置其他角色的牌，或对一名其他角色造成伤害）？",
  ["@@tj308__jizhan"] = "极斩 +黑色牌",

}

jizhan:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(jizhan.name) and
      data.card.color == Card.Black and
      (data.extra_data or {}).combo_skill and
      data.extra_data.combo_skill[jizhan.name]
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jizhan.name,
      prompt = "#tj308__jizhan-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = jizhan.name
    local room = player.room
    room:setPlayerMark(player, "@@tj308__jizhan", 0)

    local others = room:getOtherPlayers(player, false)
    if #others == 0 then
      return false
    end

    local usedTimes = player:usedSkillTimes(skillName)
    local choices = { "tj308__jizhan_discard:::" .. usedTimes, "tj308__jizhan_damage:::" .. usedTimes }
    local allChoices = table.simpleClone(choices)
    if not table.find(others, function(p) return not p:isNude() end) then
      table.remove(choices, 1)
    end

    local choice = room:askToChoice(
      player,
      {
        choices = choices,
        skill_name = skillName,
        all_choices = allChoices,
      }
    )

    if choice:startsWith("tj308__jizhan_discard") then
      local total = usedTimes
      local n = total

      repeat
        local targets = table.filter(room:getOtherPlayers(player, false), function(p)
          return not p:isNude()
        end)
        if #targets == 0 then
          break
        end

        targets = room:askToChoosePlayers(
          player,
          {
            targets = targets,
            min_num = 1,
            max_num = 1,
            prompt = "#tj308__jizhan-choose:::" .. total .. ":" .. n,
            skill_name = skillName,
            cancelable = true,
          }
        )
        if #targets == 0 then
          break
        end

        local to = targets[1]
        local cards = room:askToChooseCards(player, {
          target = to,
          min = 1,
          max = n,
          flag = "he",
          skill_name = skillName,
          prompt = "#tj308__jizhan-discard::" .. to.id .. ":" .. n,
        })
        room:throwCard(cards, skillName, to, player)
        n = n - #cards
        if n <= 0 then
          break
        end
      until total == 0 or not player:isAlive()
    else
      local tos = room:askToChoosePlayers(
        player,
        {
          targets = others,
          min_num = 1,
          max_num = 1,
          prompt = "#tj308__jizhan-damage:::" .. usedTimes,
          skill_name = skillName,
          cancelable = false,
        }
      )

      room:damage{
        from = player,
        to = tos[1],
        damage = usedTimes,
        skillName = skillName,
      }

      room:invalidateSkill(player, skillName, "-turn")
    end
  end,
})

jizhan:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(jizhan.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj308__jizhan") > 0 and data.card.color == Card.Black then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[jizhan.name] = true
    end
    if data.card.type == Card.TypeEquip then
      room:setPlayerMark(player, "@@tj308__jizhan", 1)
    else
      room:setPlayerMark(player, "@@tj308__jizhan", 0)
    end
  end,
})

jizhan:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@@tj308__jizhan", 0)
end)

-- AI: always fire when an enemy is around. Damage hits the lowest-hp enemy; discarding (only when X >= 2 and no
-- enemy is low) strips the enemy with the most cards, one target at a time.
local function jizhanEnemies(ai)
  return table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end)
end
jizhan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai) return #jizhanEnemies(ai) > 0 end,
})
jizhan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local x = ai.player:usedSkillTimes(self.skill_name)
    local low = table.find(jizhanEnemies(ai), function(p) return p.hp <= x + 1 end)
    local want = (x >= 2 and not low) and "tj308__jizhan_discard" or "tj308__jizhan_damage"
    for _, c in ipairs(choices) do
      if c:startsWith(want) then return { c }, 1 end
    end
    return { choices[#choices] }, 0
  end,
})
jizhan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets, prompt = ai:getEnabledTargets(), ai.data[2] or ""
    local pick
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then
        if prompt:startsWith("#tj308__jizhan-damage") then
          if not pick or p.hp < pick.hp then pick = p end
        elseif not pick or #p:getCardIds("he") > #pick:getCardIds("he") then
          pick = p
        end
      end
    end
    if not pick and prompt:startsWith("#tj308__jizhan-damage") then pick = targets[1] end
    return pick and { pick } or {}, 1
  end,
})

return jizhan
