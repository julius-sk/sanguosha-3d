-- General: 笮融 (tj343__zerong)
-- Skill: 残肆 (tj343__cansi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/cansi.lua (GPL-3.0)
local tj343__cansi = fk.CreateSkill {
  name = "tj343__cansi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj343__cansi"] = "残肆",
  [":tj343__cansi"] = "锁定技，准备阶段，你回复1点体力，然后你令一名其他角色回复1点体力并视为对其依次使用【杀】、【决斗】与【火攻】（其每因此受到1点伤害，你摸三张牌）。",

  ["#tj343__cansi-choose"] = "残肆：选择一名角色，令其回复1点体力，然后依次视为对其使用【杀】【决斗】【火攻】",
}

tj343__cansi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj343__cansi.name) and player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj343__cansi.name,
      }
      if player.dead then return end
    end
    if #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#tj343__cansi-choose",
      skill_name = tj343__cansi.name,
      cancelable = false,
    })[1]
    if to:isWounded() then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = tj343__cansi.name,
      }
    end
    for _, name in ipairs({"slash", "duel", "fire_attack"}) do
      if player.dead or to.dead then break end
      local card = Fk:cloneCard(name)
      card.skillName = tj343__cansi.name
      if player:canUseTo(card, to, { bypass_times = true, bypass_distances = true }) then
        room:useCard{
          from = player,
          tos = {to},
          card = card,
          extraUse = true,
          extra_data = {
            tj343__cansi_source = player.id,
            tj343__cansi_target = to.id,
          }
        }
      end
    end
  end,
})

tj343__cansi:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  is_delay_effect = true,
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    if data.card and table.contains(data.card.skillNames, tj343__cansi.name) and not player.dead then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        return use.card == data.card and use.extra_data and
          use.extra_data.tj343__cansi_source == player.id and
          use.extra_data.tj343__cansi_target == target.id
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(3, tj343__cansi.name)
  end,
})

-- AI（锁定技内部选人）：选敌人；优先满体力（回血浪费）、体力少、手牌少（难出闪/杀）的
tj343__cansi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_v
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = (ai:isEnemy(p) and 100 or 0) - p.hp * 5 - p:getHandcardNum() * 3 + (p:isWounded() and 0 or 10)
      if not best_v or v > best_v then best, best_v = p, v end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj343__cansi
