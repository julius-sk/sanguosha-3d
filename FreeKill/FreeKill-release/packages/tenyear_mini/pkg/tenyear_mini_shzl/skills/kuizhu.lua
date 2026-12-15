
local kuizhu = fk.CreateSkill {
  name = "ty_m__kuizhu",
}

Fk:loadTranslationTable{
  ["ty_m__kuizhu"] = "溃诛",
  [":ty_m__kuizhu"] = "弃牌阶段结束时，你可以选择一项：1.令至多X名角色各摸一张牌；"..
  "2.对一名体力值大于等于X的角色造成1点伤害（X为你此阶段弃置的牌数且至少为1）。",

  ["ty_m__kuizhu_choice2"] = "对一名体力值大于等于%arg的角色造成1点伤害",

  ["$ty_m__kuizhu1"] = "子通专恣，必谋而诛之！",
  ["$ty_m__kuizhu2"] = "孙綝久专，不可久忍，必溃诛！",
}

kuizhu:addAuxActiveSkill("#ty_m__kuizhu_active", {
  interaction = function(self, player)
    return UI.ComboBox { choices = { "kuizhu_choice1:::" .. self.num, "ty_m__kuizhu_choice2:::" .. self.num }}
  end,
  card_num = 0,
  min_target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    local data = self.interaction.data or ""
    if data:startsWith("kuizhu_choice1") then
      return #selected < self.num
    elseif data:startsWith("ty_m__kuizhu_choice2") then
      return #selected == 0 and to_select.hp >= self.num
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected_cards ~= 0 or #selected == 0 or not self.interaction.data then return false end
    local data = self.interaction.data or ""
    if data:startsWith("kuizhu_choice1") then
      return #selected <= self.num
    else
      return #selected == 1 and selected[1].hp >= self.num
    end
  end,
})

kuizhu:addEffect(fk.EventPhaseEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuizhu.name) and player.phase == Player.Discard
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.from == player and move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          n = n + #move.moveInfo
        end
      end
    end, Player.HistoryPhase)
    n = math.max(n, 1)
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ty_m__kuizhu_active",
      cancelable = true,
      extra_data = {
        num = n,
      }
    })
    if success and dat then
      local tos = dat.targets
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(kuizhu.name)
    local targets = event:getCostData(self).tos or {}
    local choice = event:getCostData(self).choice
    room:doIndicate(player, targets)
    if choice:startsWith("kuizhu_choice1") then
      room:notifySkillInvoked(player, kuizhu.name, "support")
      for _, p in ipairs(targets) do
        if not p.dead then
          p:drawCards(1, kuizhu.name)
        end
      end
    else
      room:notifySkillInvoked(player, kuizhu.name, "offensive")
      room:damage {
        from = player,
        to = targets[1],
        damage = 1,
        skillName = kuizhu.name,
      }
    end
  end,
})

return kuizhu
