-- General: 界张角 (tj283__jiezhangjiao)
-- Skill: 雷暴 (tj283__leibao)
-- original
local leibao = fk.CreateSkill {
  name = "tj283__leibao",
}

Fk:loadTranslationTable{
  ["tj283__leibao"] = "雷暴",
  [":tj283__leibao"] = "当你于回合外因使用或弃置而失去牌后，你可以判定；你的判定牌生效后，你可以选择一名角色进行一次判定，若结果为：♠️，你对其造成2点雷电伤害；♣️，你回复1点体力并对其造成1点雷电伤害。",

  ["#tj283__leibao-invoke"] = "雷暴：你可以进行一次判定",
  ["#tj283__leibao-choose"] = "雷暴：你可以令一名角色判定，♠你对其造成2点雷电伤害，♣你回复1点体力并对其造成1点雷电伤害",
  ["tj283__leibao_effect"] = "雷暴",
}

-- lose cards outside your turn by using or discarding them
leibao:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(leibao.name) and player.room.current ~= player then
      for _, move in ipairs(data) do
        if move.from == player and (move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonDiscard) then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = leibao.name,
      prompt = "#tj283__leibao-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:judge{
      who = player,
      reason = leibao.name,
      pattern = ".",
    }
  end,
})

-- after any of your judge cards takes effect
leibao:addEffect(fk.FinishJudge, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(leibao.name) and data.reason ~= "tj283__leibao_effect"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = leibao.name,
      prompt = "#tj283__leibao-choose",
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
    local judge = {
      who = to,
      reason = "tj283__leibao_effect",
      pattern = ".|.|spade,club",
    }
    room:judge(judge)
    if not judge.card then return end
    if judge.card.suit == Card.Spade then
      if not to.dead then
        room:damage{
          from = player,
          to = to,
          damage = 2,
          damageType = fk.ThunderDamage,
          skillName = leibao.name,
        }
      end
    elseif judge.card.suit == Card.Club then
      if not player.dead and player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = leibao.name,
        }
      end
      if not to.dead then
        room:damage{
          from = player,
          to = to,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = leibao.name,
        }
      end
    end
  end,
})

-- AI：判定免费，总是发动；第二次判定选敌人（体力少的优先）
leibao:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
leibao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p.hp + p.shield < best.hp + best.shield) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return leibao
