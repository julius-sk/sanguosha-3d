-- General: tj175__huangwudie (黄舞蝶)  Skill: 双锐
-- adapted from tenyear/pkg/tenyear_huicui/skills/shuangrui.lua (FreeKill community package, GPL-3.0)

local tj175__shuangrui = fk.CreateSkill {
  name = "tj175__shuangrui",
  related_skills = { "tj175__shouxing", "tj175__shaxue" },
}

Fk:loadTranslationTable{
  ["tj175__shuangrui"] = "双锐",
  [":tj175__shuangrui"] = "准备阶段，你可以选择一名其他角色，视为对其使用一张【杀】。若其：不在你攻击范围内，此【杀】不可被响应，你获得“狩星”直到回合结束；在你攻击范围内，此【杀】伤害+1，你获得“铩雪”直到回合结束。",

  ["#tj175__shuangrui-choose"] = "双锐：选择一名角色视为对其使用【杀】，你根据是否在其攻击范围内获得不同的技能",

  ["tj175__shuangrui_in_my_attackrange"] = "攻击范围内",
  ["tj175__shuangrui_not_in_my_attackrange"] = "攻击范围外",

}

Fk:addTargetTip{
  name = "tj175__shuangrui_tip",
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable)
    if not selectable then return end
    if player:inMyAttackRange(to_select) then
      return { { content = "tj175__shuangrui_in_my_attackrange", type = "normal" } }
    else
      return { { content = "tj175__shuangrui_not_in_my_attackrange", type = "warning" } }
    end
  end,
}

tj175__shuangrui:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj175__shuangrui.name) and player.phase == Player.Start and
      table.find(
        player.room:getOtherPlayers(player, false),
        function(p)
          return player:canUseTo(Fk:cloneCard("slash"), p, { bypass_distances = true, bypass_times = true })
        end
      )
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(
      player.room:getOtherPlayers(player, false),
      function(p)
        return player:canUseTo(Fk:cloneCard("slash"), p, { bypass_distances = true, bypass_times = true })
      end
    )
    if #targets == 0 then
      return false
    end

    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj175__shuangrui-choose",
      skill_name = tj175__shuangrui.name,
      cancelable = true,
      target_tip_name = "tj175__shuangrui_tip",
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = Fk:cloneCard("slash")
    card.skillName = tj175__shuangrui.name
    local use = {
      from = player,
      tos = { to },
      card = card,
      extraUse = true,
    }
    local skill = ""
    if player:inMyAttackRange(to) then
      skill = "tj175__shaxue"
      use.extra_data = use.extra_data or {}
      use.extra_data.shuangruiUser = player
    else
      use.disresponsiveList = table.simpleClone(room.players)
      skill = "tj175__shouxing"
    end
    room:handleAddLoseSkills(player, skill)
    room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
      room:handleAddLoseSkills(player, "-"..skill)
    end)
    if player:canUseTo(card, to, {bypass_distances = true, bypass_times = true}) then
      room:useCard(use)
    end
  end,
})

tj175__shuangrui:addEffect(fk.TargetSpecified, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.firstTarget and (data.extra_data or {}).shuangruiUser == target and target == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.use.additionalDamage = (data.use.additionalDamage or 0) + 1
  end,
})

-- 视为【杀】：攻击范围内的敌人（伤害+1）优先，体力低的优先；否则范围外的敌人（不可响应）
tj175__shuangrui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_key
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local key = (ai.player:inMyAttackRange(p) and 0 or 10) + p.hp + p.shield
        if best == nil or key < best_key then best, best_key = p, key end
      end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return tj175__shuangrui
