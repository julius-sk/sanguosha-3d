
local qiaobian = fk.CreateSkill {
  name = "wzzz__qiaobian",
}

Fk:loadTranslationTable{
  ["wzzz__qiaobian"] = "巧变",
  [":wzzz__qiaobian"] = "你可以弃置一张手牌并跳过你的一个阶段（准备阶段和结束阶段除外），若你以此法跳过了："..
  "摸牌阶段，你可以获得至多两名其他角色的各一张手牌；出牌阶段，你可以移动场上的一张牌。"..
  "回合结束时，若你本回合跳过了至少三个阶段，你可以摸两张牌。",

  ["#wzzz__qiaobian-draw"] = "巧变：你可以摸两张牌",

  ["$wzzz__qiaobian1"] = "统帅三军，怎能不识变数？",
  ["$wzzz__qiaobian2"] = "行军打仗，须得随机应变！",
}

qiaobian:addEffect(fk.EventPhaseChanging, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaobian.name) and not player:isKongcheng() and not data.skipped and
      data.phase > Player.Start and data.phase < Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local card =  player.room:askToDiscard(player, {
      skill_name = qiaobian.name,
      cancelable = true,
      min_num = 1,
      max_num = 1,
      include_equip = false,
      prompt = "#qiaobian-invoke:::"..Util.PhaseStrMapper(data.phase),
      skip = true
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.skipped = true
    room:throwCard(event:getCostData(self).cards, qiaobian.name, player, player)
    if player.dead then return end
    if data.phase == Player.Draw then
      local targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
      if #targets > 0 then
        local tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 2,
          targets = targets,
          skill_name = qiaobian.name,
          prompt = "#qiaobian-choose",
          cancelable = true,
        })
        if #tos > 0 then
          room:sortByAction(tos)
          for _, p in ipairs(tos) do
            if player.dead then return end
            if not p:isKongcheng() then
              local card_id = room:askToChooseCard(player, {
                skill_name = qiaobian.name,
                target = p,
                flag = "h",
              })
              room:obtainCard(player, card_id, false, fk.ReasonPrey, player, qiaobian.name)
            end
          end
        end
      end
    elseif data.phase == Player.Play then
      local targets = room:askToChooseToMoveCardInBoard(player, {
        prompt = "#qiaobian-move",
        skill_name = qiaobian.name,
        cancelable = true,
      })
      if #targets == 2 then
        room:askToMoveCardInBoard(player, {
          target_one = targets[1],
          target_two = targets[2],
          skill_name = qiaobian.name,
        })
      end
    end
  end,
})

qiaobian:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaobian.name) and
      #table.filter(data.phase_table, function(phase)
        return phase.who == player and phase.skipped
      end) > 2
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qiaobian.name,
      prompt = "#wzzz__qiaobian-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, qiaobian.name)
  end,
})

return qiaobian
