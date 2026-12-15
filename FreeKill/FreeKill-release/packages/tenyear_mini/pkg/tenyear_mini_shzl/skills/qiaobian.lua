
local qiaobian = fk.CreateSkill {
  name = "ty_m__qiaobian",
}

Fk:loadTranslationTable{
  ["ty_m__qiaobian"] = "巧变",
  [":ty_m__qiaobian"] = "你可以跳过除准备阶段和结束阶段外的一个阶段。"..
  "若你跳过判定阶段或弃牌阶段，则弃置一张牌；"..
  "若你跳过摸牌阶段，则你可以获得至多两名其他角色的各一张手牌；"..
  "若你跳过出牌阶段，则你可以将一名角色场上的一张牌移动至另一名角色的相应位置，然后视为对其中一名角色使用一张【杀】。",

  ["#ty_m__qiaobian-invoke"] = "巧变：你可以弃一张牌，跳过 %arg",
  ["#ty_m__qiaobian-skip"] = "巧变：你可以跳过 %arg",
  ["#ty_m__qiaobian-choose"] = "巧变：你可以获得至多两名角色各一张手牌",
  ["#ty_m__qiaobian-move"] = "巧变：你可以选择两名角色，移动场上的一张牌，然后视为对其中一名角色使用【杀】",
  ["#ty_m__qiaobian-slash"] = "巧变：视为对其中一名角色使用一张【杀】",

  ["$ty_m__qiaobian1"] = "兵无常势，水无常形。",
  ["$ty_m__qiaobian2"] = "用兵之道，变化万千。",
}

qiaobian:addEffect(fk.EventPhaseChanging, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(qiaobian.name) and not data.skipped then
      if data.phase == Player.Judge or data.phase == Player.Discard then
        return not player:isNude()
      elseif data.phase == Player.Draw or data.phase == Player.Play then
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if data.phase == Player.Judge or data.phase == Player.Discard then
      local card = room:askToDiscard(player, {
        skill_name = qiaobian.name,
        cancelable = true,
        min_num = 1,
        max_num = 1,
        include_equip = true,
        prompt = "#ty_m__qiaobian-invoke:::"..Util.PhaseStrMapper(data.phase),
        skip = true
      })
      if #card > 0 then
        event:setCostData(self, { cards = card })
        return true
      end
    elseif data.phase == Player.Draw or data.phase == Player.Play then
      if room:askToSkillInvoke(player, {
        skill_name = qiaobian.name,
        prompt = "#ty_m__qiaobian-skip:::"..Util.PhaseStrMapper(data.phase),
      }) then
        event:setCostData(self, nil)
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.skipped = true
    if event:getCostData(self) then
      room:throwCard(event:getCostData(self).cards, qiaobian.name, player, player)
    else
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
            prompt = "#ty_m__qiaobian-choose",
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
          prompt = "#ty_m__qiaobian-move",
          skill_name = qiaobian.name,
          cancelable = true,
        })
        if #targets == 2 then
          room:askToMoveCardInBoard(player, {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = qiaobian.name,
          })
          if player.dead then return end
          targets = table.filter(targets, function (p)
            return not p.dead and player:canUseTo(Fk:cloneCard("slash"), p, { bypass_distances = true, bypass_times = true })
          end)
          if #targets > 0 then
            local to = room:askToChoosePlayers(player, {
              targets = targets,
              min_num = 1,
              max_num = 1,
              prompt = "#ty_m__qiaobian-slash",
              skill_name = qiaobian.name,
              cancelable = false,
            })[1]
            room:useVirtualCard("slash", {}, player, to, qiaobian.name, true)
          end
        end
      end
    end
  end,
})

return qiaobian
