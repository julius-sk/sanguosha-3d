-- General: tj347__matie (马铁)  Skill: 驱险
-- adapted from tenyear/pkg/tenyear_huicui/skills/quxian.lua

local tj347__quxian = fk.CreateSkill {
  name = "tj347__quxian",
}

Fk:loadTranslationTable{
  ["tj347__quxian"] = "驱险",
  [":tj347__quxian"] = "回合开始或结束时，你可以从牌堆中获得一张【杀】并选择一名其他角色，攻击范围内包含其的角色依次选择是否对其使用一张【杀】，当有角色以此法使用【杀】时，你摸一张牌。然后若其未因此受到伤害，未选择使用【杀】的角色各失去X点体力（X为选择使用【杀】的角色数）。",

  ["#tj347__quxian-choose"] = "驱险：选择一名角色，攻击范围含有其的其他角色可以对其使用【杀】",
  ["#tj347__quxian-use"] = "驱险：你可以对 %dest 使用【杀】",
}


---@type TrigSkelSpec<TurnFunc>
local spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj347__quxian.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule("slash", 1)
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, tj347__quxian.name, nil, false, player)
    end
    if player.dead then return end
    local targets = room:getOtherPlayers(player, false)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = tj347__quxian.name,
      prompt = "#tj347__quxian-choose",
      cancelable = false,
    })[1]
    targets = table.filter(room.players, function (p)
      return not p.dead and p:inMyAttackRange(to)
    end)
    if #targets == 0 then return end
    local x = 0
    local to_loseHp = {}
    local no_damage = true
    for _, p in ipairs(targets) do
      if to.dead then break end
      if not p.dead then
        local use = room:askToUseCard(p, {
          skill_name = tj347__quxian.name,
          pattern = "slash",
          prompt = "#tj347__quxian-use::"..to.id,
          extra_data = {
            bypass_times = true,
            exclusive_targets = {to.id},
          }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
          x = x + 1
          if not player.dead then
            player:drawCards(1, tj347__quxian.name)
          end
          if use.damageDealt and use.damageDealt[to] then
            no_damage = false
          end
        else
          table.insert(to_loseHp, p)
        end
      end
    end
    if no_damage then
      if x > 0 then
        for _, p in ipairs(to_loseHp) do
          if not p.dead then
            room:loseHp(p, x, tj347__quxian.name)
          end
        end
      end
    end
  end,
}

tj347__quxian:addEffect(fk.TurnStart, spec)
tj347__quxian:addEffect(fk.TurnEnd, spec)

-- AI：总是发动（先白拿一张【杀】）；目标选攻击范围内己方角色最多的敌人（敌人不愿出杀还要失去体力）。
tj347__quxian:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj347__quxian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_val
    for _, to in ipairs(ai:getEnabledTargets()) do
      local v = ai:isEnemy(to) and 100 or 0
      for _, p in ipairs(ai.room.alive_players) do
        if p ~= to and p:inMyAttackRange(to) then
          v = v + (ai:isFriend(p) and 10 or 3)
        end
      end
      v = v - to.hp
      if not best_val or v > best_val then best, best_val = to, v end
    end
    return best and { best } or {}, 1
  end,
})

return tj347__quxian
