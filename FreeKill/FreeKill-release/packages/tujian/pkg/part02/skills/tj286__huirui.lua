-- General: 威马腾 (tj286__weimateng) / Skill: 挥锐 (tj286__huirui)
-- adapted from tenyear/pkg/tenyear_wei/skills/huirui.lua (FreeKill community package, GPL-3.0)

local tj286__huirui = fk.CreateSkill {
  name = "tj286__huirui",
}

Fk:loadTranslationTable{
  ["tj286__huirui"] = "挥锐",
  [":tj286__huirui"] = "出牌阶段开始或受到伤害后，你可以选择一项：1.获得两个“骑”;2.移动场上任意一个“骑”至任意其他角色处；3.你视为使用一张【杀】。",

  ["#tj286__huirui-invoke"] = "挥锐：选择一项效果",
  ["tj286__huirui_gain"] = "获得2个“骑”",
  ["tj286__huirui_move"] = "移动场上1个“骑”给其他角色",
  ["tj286__huirui_slash"] = "视为使用一张【杀】",

}

tj286__huirui:addAuxActiveSkill("#tj286__huirui_active", {
  interaction = function(self, player)
    local all_choices = { "tj286__huirui_gain", "tj286__huirui_move", "tj286__huirui_slash" }
    local choices = table.simpleClone(all_choices)
    if table.every(Fk:currentRoom().alive_players, function(p)
      return p:getMark("@tj286__heqi") == 0
    end) then
      table.remove(choices, 2)
    end
    return UI.OptionBox { options = choices, all_options = all_choices }
  end,
  card_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if self.interaction.data == "tj286__huirui_move" then
      if #selected == 0 then
        return to_select:getMark("@tj286__heqi") > 0
      else
        return #selected == 1 and to_select ~= player
      end
    elseif self.interaction.data == "tj286__huirui_slash" then
      --使用【杀】有距离限制且仅可指定1个目标
      local slash = Fk:cloneCard("slash")
      slash.skillName = tj286__huirui.name
      return player:canUseTo(slash, to_select, { bypass_times = true })
    end
  end,
  feasible = function(self, player, selected, selected_cards, card)
    if self.interaction.data == "tj286__huirui_move" then
      return #selected == 2
    elseif self.interaction.data == "tj286__huirui_slash" then
      return #selected == 1
    end
    return true
  end,
})

---@type TrigSkelSpec<TrigFunc>
local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#tj286__huirui_active",
      prompt = "#tj286__huirui-invoke",
      cancelable = true,
      skip = true,
    })
    if success and dat then
      if dat.interaction == "tj286__huirui_move" then
        room:removePlayerMark(dat.targets[1], "@tj286__heqi", 1)
        room:addPlayerMark(dat.targets[2], "@tj286__heqi", 1)
      elseif dat.interaction == "tj286__huirui_slash" then
        room:useCard {
          from = player,
          card = Fk:cloneCard("slash", Card.NoSuit, 0, tj286__huirui.name),
          tos = dat.targets,
          extraUse = true
        }
      else
        room:addPlayerMark(player, "@tj286__heqi", 2)
      end
    else
      room:addPlayerMark(player, "@tj286__heqi", 2)
    end
  end
}

--实测是必发效果（点取消会自动加标记）
tj286__huirui:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj286__huirui.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

tj286__huirui:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:hasSkill(tj286__huirui.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

-- AI: 有残血敌人能被【杀】到就出杀；否则把自己（或队友）的“骑”移给体力最低的敌人；都不行就获得 2 个“骑”
tj286__huirui:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "#tj286__huirui_active" then return nil end
    local player = ai.player
    local skill = Fk.skills["#tj286__huirui_active"]
    local choices = skill:interaction(player).choices or {}
    local enemies = table.filter(ai.room:getOtherPlayers(player, false), function(p) return ai:isEnemy(p) end)
    table.sort(enemies, function(a, b) return a.hp < b.hp end)
    local slash = Fk:cloneCard("slash")
    slash.skillName = self.skill_name
    for _, p in ipairs(enemies) do
      if p.hp <= 1 and player:canUseTo(slash, p, { bypass_times = true }) then
        ai.handler:update("Interaction", "1", "update", "tj286__huirui_slash")
        return { {}, { p }, "tj286__huirui_slash" }, 1
      end
    end
    if table.contains(choices, "tj286__huirui_move") and #enemies > 0 then
      local src = table.find(ai.room:getOtherPlayers(player, false), function(p)
        return ai:isFriend(p) and p:getMark("@tj286__heqi") > 0
      end)
      if not src and player:getMark("@tj286__heqi") > 0 then src = player end
      if src then
        ai.handler:update("Interaction", "1", "update", "tj286__huirui_move")
        return { {}, { src, enemies[1] }, "tj286__huirui_move" }, 1
      end
    end
    ai.handler:update("Interaction", "1", "update", "tj286__huirui_gain")
    return { {}, {}, "tj286__huirui_gain" }, 1
  end,
})

return tj286__huirui
