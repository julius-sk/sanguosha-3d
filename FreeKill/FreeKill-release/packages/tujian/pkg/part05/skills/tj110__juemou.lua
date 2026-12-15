-- 谋姜维 (tj110__moujiangwei) / 绝谋 (tj110__juemou)
-- adapted from tenyear/pkg/tenyear_mou/skills/juemou.lua (FreeKill community package, GPL-3.0)

local tj110__juemou = fk.CreateSkill {
  name = "tj110__juemou",
  tags = { Skill.Switch },
  dynamic_desc = function(self, player)
    return player:getMark("tj110__juemou_upgrade") > 0 and "tj110__juemou_up" or "tj110__juemou"
  end,
}

Fk:loadTranslationTable{
  ["tj110__juemou"] = "绝谋",
  [":tj110__juemou"] = "转换技，游戏开始时可自选状态。当你使用锦囊牌时，你可以：①对自己造成1点伤害并摸X张牌（X为已损失体力值）；②令一名角色弃置另一名角色一张牌并受到其造成的1点伤害。若你因此伤害进入濒死状态，你将体力值回复至1点。",
  [":tj110__juemou_up"] = "转换技，游戏开始时可自选状态。当你使用锦囊牌时，或回合开始和结束时，你可以：①对自己造成1点伤害并摸X张牌（X为已损失体力值）；②令一名角色弃置另一名角色一张牌并受到其造成的1点伤害。若你因此伤害进入濒死状态，你将体力值回复至1点。",

  ["#tj110__juemou-yang"] = "绝谋：你可对自己造成1点伤害并摸已损失体力值张牌",
  ["#tj110__juemou-yin"] = "绝谋：请选择一名角色弃置另一名角色1张牌",

  ["tj110__juemou_discard"] = "被弃置牌",
  ["tj110__juemou_damage"] = "受到伤害",

}

local U = require "packages.utility.utility"

local juemouOnCost = function(self, event, target, player, data)
  ---@type string
  local skillName = tj110__juemou.name
  local room = player.room
  if player:getSwitchSkillState(tj110__juemou.name) == fk.SwitchYang then
    if room:askToSkillInvoke(player, { skill_name = skillName, prompt = "#tj110__juemou-yang" }) then
      event:setCostData(self, { switchStatus = fk.SwitchYang })
      return true
    end

    return false
  end

  local tos = room:askToChoosePlayers(
    player,
    {
      min_num = 2,
      max_num = 2,
      targets = room:getAlivePlayers(false),
      skill_name = skillName,
      prompt = "#tj110__juemou-yin",
      target_tip_name = "tj110__juemou_tip",
    }
  )

  if #tos == 2 then
    event:setCostData(self, { switchStatus = fk.SwitchYin, tos = tos })
    return true
  end
end

local juemouOnUse = function(self, event, target, player, data)
  ---@type string
  local skillName = tj110__juemou.name
  local room = player.room
  local switchStatus = event:getCostData(self).switchStatus
  U.SetSwitchSkillState(player, skillName, switchStatus == fk.SwitchYang and fk.SwitchYin or fk.SwitchYang)

  if switchStatus == fk.SwitchYang then
    room:damage{
      from = player,
      to = player,
      damage = 1,
      skillName = skillName,
    }

    if player:isAlive() then
      player:drawCards(player:getLostHp(), skillName)
    end
  else
    local tos = event:getCostData(self).tos
    if not tos[2]:isNude() then
      local cid = room:askToChooseCard(
        tos[1],
        {
          flag = "he",
          target = tos[2],
          skill_name = skillName,
        }
      )

      room:throwCard(cid, skillName, tos[2], tos[1])
    end

    if tos[1]:isAlive() and tos[2]:isAlive() then
      room:damage{
        from = tos[2],
        to = tos[1],
        damage = 1,
        skillName = skillName,
      }
    end
  end
end

tj110__juemou:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card.type == Card.TypeTrick and player:hasSkill(tj110__juemou.name)
  end,
  on_cost = juemouOnCost,
  on_use = juemouOnUse,
})

tj110__juemou:addEffect(fk.TurnStart, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj110__juemou.name) and player:getMark("tj110__juemou_upgrade") > 0
  end,
  on_cost = juemouOnCost,
  on_use = juemouOnUse,
})

tj110__juemou:addEffect(fk.TurnEnd, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj110__juemou.name) and player:getMark("tj110__juemou_upgrade") > 0
  end,
  on_cost = juemouOnCost,
  on_use = juemouOnUse,
})

tj110__juemou:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(tj110__juemou.name, true) and
      player.hp < 1 and data.damage and
      data.damage.skillName == tj110__juemou.name
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1 - player.hp,
      recoverBy = player,
      skillName = tj110__juemou.name,
    }
  end,
})

tj110__juemou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj110__juemou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj110__juemou.name
    local room = player.room
    local choice = room:askToChoice(
      player,
      {
        choices = { "tymou_switch:::" .. skillName .. ":yang", "tymou_switch:::" .. skillName .. ":yin" },
        skill_name = skillName,
        prompt = "#tymou_switch-choice:::" .. skillName,
      }
    )
    U.SetSwitchSkillState(player, skillName, choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin)
  end,
})

tj110__juemou:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "tj110__juemou_upgrade", 0)
end)

Fk:addTargetTip{
  name = "tj110__juemou_tip",
  target_tip = function(_, _, to_select, selected, _, _, selectable)
    if not selectable then
      return
    end

    if #selected > 0 and to_select ~= selected[1] then
      return "tj110__juemou_discard"
    end

    return "tj110__juemou_damage"
  end,
}

-- AI 阳：濒死会回到 1 点，所以体力 1 时等于白摸；体力 ≥3 或能摸 ≥3 张时也发动
tj110__juemou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local p = ai.player
    return p.hp <= 1 or p.hp >= 3 or p:getLostHp() + 1 >= 3
  end,
})

-- AI 阴：前者弃后者一张牌并受到后者 1 点伤害；推演所有组合取收益最高（通常两个敌人）
tj110__juemou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best, best_val = nil, 0
    for _, a in ipairs(targets) do
      for _, b in ipairs(targets) do
        if a ~= b then
          local v = ai:getBenefitOfEvents(function(logic)
            local ids = b:getCardIds("he")
            if #ids > 0 then logic:throwCard({ ids[1] }, self.skill_name, b, a) end
            logic:damage { from = b, to = a, damage = 1, skillName = self.skill_name }
          end)
          if v > best_val then best, best_val = { a, b }, v end
        end
      end
    end
    if not best then return {}, 0 end
    return best, best_val
  end,
})

return tj110__juemou
