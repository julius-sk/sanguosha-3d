local kuizhu = fk.CreateSkill {
  name = "mini__kuizhu",
}

Fk:loadTranslationTable{
  ["mini__kuizhu"] = "溃诛",
  [":mini__kuizhu"] = "弃牌阶段结束时，你可以选择一项：1.令至多X名角色各摸一张牌；"..
  "2.对任意名体力值之和不大于X的角色各造成1点伤害（X为你此阶段弃置的牌数）。",

  ["mini__kuizhu_choice2"] = "对任意名体力值之和不大于%arg的角色造成1点伤害",

  ["$mini__kuizhu1"] = "东吴之主，岂是贪生怕死之辈？",
  ["$mini__kuizhu2"] = "欺朕年幼？有胆，便一决雌雄！",
}

kuizhu:addAuxActiveSkill("#mini__kuizhu_active", {
  interaction = function(self, player)
    return UI.ComboBox { choices = { "kuizhu_choice1:::" .. self.num, "mini__kuizhu_choice2:::" .. self.num }}
  end,
  card_num = 0,
  min_target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    local data = self.interaction.data or ""
    if data:startsWith("kuizhu_choice1") then
      return #selected < self.num
    elseif data:startsWith("mini__kuizhu_choice2") then
      local n = to_select.hp
      for _, p in ipairs(selected) do
        n = n + p.hp
      end
      return n <= self.num
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected_cards ~= 0 or #selected == 0 or not self.interaction.data then return false end
    local data = self.interaction.data or ""
    if data:startsWith("kuizhu_choice1") then
      return #selected <= self.num
    else
      local n = 0
      for _, p in ipairs(selected) do
        n = n + p.hp
      end
      return n <= self.num
    end
  end,
})

kuizhu:addEffect(fk.EventPhaseEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuizhu.name) and player.phase == Player.Discard and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
            return true
          end
        end
      end, Player.HistoryPhase) > 0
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
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini__kuizhu_active",
      cancelable = true,
      extra_data = {
        num = n,
      }
    })
    if success and dat then
      local tos = dat.targets
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos, choice = dat.interaction})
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
      for _, p in ipairs(targets) do
        if not p.dead then
          room:damage {
            from = player,
            to = p,
            damage = 1,
            skillName = kuizhu.name,
          }
        end
      end
    end
  end,
})

return kuizhu
