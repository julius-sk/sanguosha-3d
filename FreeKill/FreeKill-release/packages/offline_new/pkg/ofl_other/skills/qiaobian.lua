local qiaobian = fk.CreateSkill {
  name = "ofl_ex__qiaobian",
}

Fk:loadTranslationTable{
  ["ofl_ex__qiaobian"] = "巧变",
  [":ofl_ex__qiaobian"] = "每轮开始时，你可以与一名你于上轮未以此法选择过的角色各摸一张牌。本轮其回合内：" ..
  "你可以弃置一张牌跳过其一个<a href='#MainPhase'>主要阶段</a>，若为：摸牌阶段，其获得至多两名角色各一张手牌；出牌阶段，其可以移动场上一张牌。",

  ["#MainPhase"] = "判定阶段、摸牌阶段、出牌阶段、弃牌阶段",
  ["@@ofl_ex__qiaobian_target-round"] = "巧变",
  ["#ofl_ex__qiaobian-choose"] = "巧变：你可与一名上轮未选择过的角色各摸一张牌，本轮其回合内你可弃牌跳过其主要阶段",
  ["#ofl_ex__qiaobian-invoke"] = "巧变：你可以弃一张牌，跳过 %dest 的 %arg",
  ["#ofl_ex__qiaobian-prey"] = "巧变：请选择一至两名有手牌的角色，获得这些角色各一张手牌",
  ["#ofl_ex__qiaobian-move"] = "巧变：你可以移动场上的一张牌",
}

qiaobian:addEffect(fk.RoundStart, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(qiaobian.name) and
      table.find(player.room.alive_players, function(p)
        return player:getMark("ofl_ex__qiaobian_targeted-round") ~= p.id
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room

    local targets = table.filter(room.alive_players, function(p)
      return player:getMark("ofl_ex__qiaobian_targeted-round") ~= p.id
    end)

    if #targets == 0 then
      return false
    end

    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = qiaobian.name,
        prompt = "#ofl_ex__qiaobian-choose",
      }
    )

    if #tos > 0 then
      room:setPlayerMark(player, "ofl_ex__qiaobian_targeted", tos[1].id)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = qiaobian.name
    local room = player.room
    local to = event:getCostData(self).tos[1]

    room:addTableMark(to, "@@ofl_ex__qiaobian_target-round", player.id)
    player:drawCards(1, skillName)
    to:drawCards(1, skillName)
  end,

  can_refresh = function(self, event, target, player, data)
    return player:getMark("ofl_ex__qiaobian_targeted") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "ofl_ex__qiaobian_targeted-round", player:getMark("ofl_ex__qiaobian_targeted"))
    room:setPlayerMark(player, "ofl_ex__qiaobian_targeted", 0)
  end,
})

qiaobian:addEffect(fk.EventPhaseChanging, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return
      table.contains(target:getTableMark("@@ofl_ex__qiaobian_target-round"), player.id) and
      not player:isKongcheng() and
      not data.skipped and
      data.phase > Player.Start and
      data.phase < Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local card = player.room:askToDiscard(
      player,
      {
        skill_name = qiaobian.name,
        cancelable = true,
        min_num = 1,
        max_num = 1,
        include_equip = true,
        prompt = "#ofl_ex__qiaobian-invoke::" .. target.id .. ":" .. Util.PhaseStrMapper(data.phase),
        skip = true,
      }
    )
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = qiaobian.name
    local room = player.room
    data.skipped = true
    room:throwCard(event:getCostData(self).cards, skillName, player, player)

    if not target:isAlive() then
      return false
    end

    if data.phase == Player.Draw then
      local targets = table.filter(room:getOtherPlayers(target, false), function(p)
        return not p:isKongcheng()
      end)

      if #targets > 0 then
        local tos = room:askToChoosePlayers(
          target,
          {
            min_num = 1,
            max_num = 2,
            targets = targets,
            skill_name = skillName,
            prompt = "#ofl_ex__qiaobian-prey",
            cancelable = false,
          }
        )
        if #tos > 0 then
          room:sortByAction(tos)
          for _, p in ipairs(tos) do
            if not target:isAlive() then
              return false
            end

            if not p:isKongcheng() then
              local cardId = room:askToChooseCard(
                target,
                {
                  skill_name = skillName,
                  target = p,
                  flag = "h",
                }
              )
              room:obtainCard(target, cardId, false, fk.ReasonPrey, target, skillName)
            end
          end
        end
      end
    elseif data.phase == Player.Play then
      local targets = room:askToChooseToMoveCardInBoard(
        target,
        {
          prompt = "#ofl_ex__qiaobian-move",
          skill_name = skillName,
          cancelable = true,
        }
      )
      if #targets == 2 then
        room:askToMoveCardInBoard(
          target,
          {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = skillName,
          }
        )
      end
    end
  end,
})

return qiaobian
