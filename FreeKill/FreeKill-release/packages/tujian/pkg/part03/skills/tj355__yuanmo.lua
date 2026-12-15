-- General: tj355__yanghong (杨弘)  Skill: 远谟
-- adapted from tenyear/pkg/tenyear_huicui/skills/yuanmo.lua

local tj355__yuanmo = fk.CreateSkill {
  name = "tj355__yuanmo",
}

Fk:loadTranslationTable{
  ["tj355__yuanmo"] = "远谟",
  [":tj355__yuanmo"] = "准备阶段或当你受到伤害后，你可以选择一项：攻击范围+1，若有角色因此进入你的攻击范围，你可以获得其中任意名角色各一张牌；攻击范围-1，摸2张牌。结束阶段，若你攻击范围内没有角色，你可以令你的攻击范围+1。",

  ["@tj355__yuanmo"] = "攻击范围",
  ["#tj355__yuanmo-invoke"] = "远谟：是否令你的攻击范围+1？",
  ["tj355__yuanmo_add"] = "攻击范围+1，获得因此进入攻击范围的角色各一张牌",
  ["tj355__yuanmo_minus"] = "攻击范围-1，摸两张牌",
  ["#tj355__yuanmo-choose"] = "远谟：你可以获得其中任意名角色各一张牌",
  ["#tj355__yuanmo-prey"] = "远谟：获得 %dest 一张牌",
}

tj355__yuanmo:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj355__yuanmo.name) and player.phase == Player.Finish and
      table.every(player.room:getOtherPlayers(player, false), function(p)
        return not player:inMyAttackRange(p)
      end)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj355__yuanmo.name,
      prompt = "#tj355__yuanmo-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj355__yuanmo", player:getMark("@tj355__yuanmo") + 1)  --此处不能用addMark
  end,
})

local spec = {
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = {"tj355__yuanmo_add", "tj355__yuanmo_minus", "Cancel"},
      skill_name = tj355__yuanmo.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {choice = choice})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "tj355__yuanmo_add" then
      local orig_targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return player:inMyAttackRange(p)
      end)
      room:setPlayerMark(player, "@tj355__yuanmo", player:getMark("@tj355__yuanmo") + 1)
      local targets = {}
      for _, p in ipairs(room:getOtherPlayers(player, false)) do
        if player:inMyAttackRange(p) and not table.contains(orig_targets, p) and not p:isNude() then
          table.insert(targets, p)
        end
      end
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = #targets,
        skill_name = tj355__yuanmo.name,
        prompt = "#tj355__yuanmo-choose",
      })
      if #tos > 0 then
        room:sortByAction(tos)
        for _, p in ipairs(tos) do
          if player.dead then break end
          if not p.dead and not p:isNude() then
            local card = room:askToChooseCard(player, {
              target = p,
              flag = "he",
              skill_name = tj355__yuanmo.name,
              prompt = "#tj355__yuanmo-prey::" .. p.id,
            })
            room:obtainCard(player, card, false, fk.ReasonPrey, player, tj355__yuanmo.name)
          end
        end
      end
    else
      room:setPlayerMark(player, "@tj355__yuanmo", player:getMark("@tj355__yuanmo") - 1)
      player:drawCards(2, tj355__yuanmo.name)
    end
  end,
}

tj355__yuanmo:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj355__yuanmo.name) and player.phase == Player.Start
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj355__yuanmo:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj355__yuanmo.name)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj355__yuanmo:addEffect("atkrange", {
  correct_func = function (self, from, to)
    return from:getMark("@tj355__yuanmo")
  end,
})

-- AI：结束阶段的“攻击范围+1”免费，总是发动。
--     准备阶段/受伤后：+1 会让有牌的敌人新进入攻击范围就选 +1（并拿他们的牌）；
--     否则攻击范围 ≥2 或手里没【杀】时选 -1 摸两张；都不满足就 +1。从不取消。
tj355__yuanmo:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj355__yuanmo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    local range = player:getAttackRange()
    local newEnemy = table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and not p:isNude() and not player:inMyAttackRange(p) and
        player:distanceTo(p) <= range + 1
    end)
    if newEnemy then return { "tj355__yuanmo_add" }, 1 end
    local hasSlash = table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    if range >= 2 or not hasSlash then return { "tj355__yuanmo_minus" }, 1 end
    return { "tj355__yuanmo_add" }, 1
  end,
})
-- 获得新进入攻击范围的角色的牌：只拿敌人的
tj355__yuanmo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ret = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    return ret, #ret
  end,
})

return tj355__yuanmo
