--- 本技能用于检测整肃的进度
local mobile_zhengsu_recorder = fk.CreateSkill{
  name = "#mobile_zhengsu_recorder",
}

---@param player ServerPlayer
---@param choice string
---@param value any
local setZhengsuMark = function (player, choice, value)
  local mark_name = "@[zhengsu]" .. choice
  local mark = player:getMark(mark_name)
  if type(mark) ~= "table" then return end
  mark[1] = value
  player.room:setPlayerMark(player, mark_name, mark)
end

local mark1, mark2, mark3 = "@[zhengsu]bianzhen", "@[zhengsu]leijin", "@[zhengsu]mingzhi"

-- 约定整肃技能的第三个语音为失败语音
local broadcastFailure = function (player, choice)
  setZhengsuMark(player, choice, "zhengsu_failure")
  local mark_name = "@[zhengsu]" .. choice
  local mark = player:getMark(mark_name)
  if type(mark) ~= "table" then return end
  for _, v in ipairs(mark[2]) do
    local skillName = v[2]
    player:broadcastSkillInvoke(skillName, 3)
  end
end

-- 使用牌时，动态检测“擂进”和“变阵”进度
mobile_zhengsu_recorder:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    if target == player and player.phase == Player.Play and not player.dead then
      return type(player:getTableMark(mark1)[1]) == "table"
      or type(player:getTableMark(mark2)[1]) == "table"
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local mark = player:getTableMark(mark1)
    -- 变阵：无色牌不计入
    if data.card.suit ~= Card.NoSuit and type(mark[2]) == "table" then
      local value = mark[1]
      local suit = data.card:getSuitString(true)
      if table.find(value, function(v) return v ~= suit end) then
        broadcastFailure(player, "bianzhen")
      else
        table.insert(value, suit)
        if #value > 2 then table.remove(value, 1) end
        setZhengsuMark(player, "bianzhen", value)
      end
    end
    mark = player:getTableMark(mark2)
    -- 擂进： 0点数牌不计入
    if data.card.number > 0 and type(mark[1]) == "table"  then
      local value = mark[1]
      if #value > 0 and data.card.number <= value[#value] then
        broadcastFailure(player, "leijin")
      else
        table.insert(value, data.card.number)
        if #value > 3 then table.remove(value, 1) end
        setZhengsuMark(player, "leijin", value)
      end
    end
    mark = player:getTableMark(mark2)
  end,
})

-- 弃牌时，动态检测“鸣止”进度
mobile_zhengsu_recorder:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player.dead and player.phase == Player.Discard then
      return type(player:getTableMark(mark3)[1]) == "table"
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local mark = player:getTableMark("@[zhengsu]mingzhi")
    local value = mark[1]
    for _, move in ipairs(data) do
      if move.from == player and move.skillName == "phase_discard" then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            local suit = Fk:getCardById(info.cardId):getSuitString(true)
            if not table.insertIfNeed(value, suit) then
              broadcastFailure(player, "zhengsu_mingzhi")
              return
            end
          end
        end
      end
    end
    setZhengsuMark(player, "mingzhi", value)
  end,
})

-- “擂进”和“变阵”在出牌阶段结束时计算，鸣止在弃牌阶段结束时结算
mobile_zhengsu_recorder:addEffect(fk.EventPhaseEnd, {
  can_refresh = function(self, event, target, player, data)
    if player.dead or target ~= player then return end
    if data.phase == Player.Play then
      return type(player:getTableMark(mark1)[1]) == "table"
      or type(player:getTableMark(mark2)[1]) == "table"
    elseif data.phase == Player.Discard then
      return type(player:getTableMark(mark3)[1]) == "table"
    end
  end,
  on_refresh = function(self, event, target, player, data)
    if data.phase == Player.Play then
      local value = player:getTableMark(mark1)[1]
      -- 变阵，2张相同花色的牌
      if type(value) == "table" then
        if #value >= 2 then
          setZhengsuMark(player, "bianzhen", "zhengsu_success")
        else
          broadcastFailure(player, "bianzhen")
        end
      end
      -- 擂进，3张点数递增的牌
      value = player:getTableMark(mark2)[1]
      if type(value) == "table" then
        if #value >= 3 then
          setZhengsuMark(player, "leijin", "zhengsu_success")
        else
          broadcastFailure(player, "leijin")
        end
      end
    else
      local value = player:getTableMark(mark3)[1]
      if #value >= 2 then
        setZhengsuMark(player, "mingzhi", "zhengsu_success")
      else
        broadcastFailure(player, "mingzhi")
      end
    end
  end,
})

--- 回合结束时，清除所有整肃标记
mobile_zhengsu_recorder:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, mark in ipairs({mark1, mark2, mark3}) do
      if player:getMark(mark) ~= 0 then
        room:setPlayerMark(player, mark, 0)
      end
    end
  end,
})

return mobile_zhengsu_recorder
