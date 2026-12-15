
local luxing = fk.CreateSkill {
  name = "luxing",
}

Fk:loadTranslationTable{
  ["luxing"] = "颅行",
  [":luxing"] = "你当前回合获得的牌称为“颅行”牌，可以当【过河拆桥】使用。"..
  "你弃置其他角色的牌后，若其武将牌上人头数为X，你可以对其造成X点伤害（X为你“颅行”牌数量）。",

  ["@@luxing-inhand-turn"] = "颅行",
  ["#luxing"] = "颅行：将一张“颅行”牌当【过河拆桥】使用",
  ["#luxing-invoke"] = "颅行：是否对 %dest 造成%arg点伤害？",

  ["$luxing1"] = "",
  ["$luxing2"] = "",
}

luxing:addEffect("viewas", {
  anim_type = "control",
  pattern = "dismantlement",
  prompt = "#luxing",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|hand",
  },
  card_filter = function (self, player, to_select, selected, selected_targets)
    return #selected == 0 and Fk:getCardById(to_select, true):getMark("@@luxing-inhand-turn") > 0
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("dismantlement")
    c.skillName = luxing.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

---@param general string
---@return integer
local luxingNum = function(general)
  if general == "" then return 0 end
  --找武将真名
  local g = Fk.generals[general].trueName
  if g:startsWith("god") then
    g = string.sub(g, 4)
  end
  if g == "shichangshi" then  --十常侍
    return 10
  elseif table.contains({
    "yuantanyuanshangyuanxi",  --三次元
    "liubeiguanyuzhangfei",  --刘关张
    "zhangjiaozhangbaozhangliang",  --张角三兄弟
  }, g) then
    return 3
  elseif g == "wuhushangjiang" or g == "hanshiwuhu" then  --五虎
    return 5
  end
  --如果没有真名武将，则按本武将翻译名
  local name = Fk:translate(g, "zh_CN")
  if Fk:translate(g, "zh_CN") == g then
    name = Fk:translate(general, "zh_CN")
  end
  --名字带·的歪果仁
  if string.find(name, "·") then return 1 end
  --三字以下默认单将
  if utf8.len(name) <= 3 then
    return 1
  else
    --线下包、diy默认1
    if table.contains({ "offline_new", "gamemode", "brainhole_new", "lunar" }, Fk.generals[general].package.extensionName) then
      return 1
    end
    --特判
    if table.contains({
      "wolong",  --卧龙
      "nanhualaoxian",  --南华老仙
      "nianshou",  --年兽
    }, g) then
      return 1
    end
    --XX公主、XX大王系列
    if g:endsWith("gongzhu") or g:endsWith("dawang") then
      return 1
    end
    --排除前缀 eg.族诸葛乔 志朱士行 缘檀石槐
    if table.find({ "族", "志", "缘" }, function (suffix)
      return name:startsWith(suffix)
    end) then
      return 1
    end
    --排除复姓 eg.夏侯令女 诸葛若雪 秃发树机能
    if table.find({
      "诸葛", "司马", "夏侯", "皇甫", "公孙", "太史", "毌丘", "令狐", "淳于", "钟离", "高堂",
      "拓跋", "秃发", "慕容", "上官", "北宫", "欧阳",
    }, function (surname)
      return name:startsWith(surname)
    end) then
      return 1
    end
  end
  return 2
end

---@param player ServerPlayer
---@param src ServerPlayer
---@return boolean
local targetFilter = function(player, src)
  return not player.dead and
    #table.filter(src:getCardIds("h"), function (id)
      return Fk:getCardById(id, true):getMark("@@luxing-inhand-turn") > 0
    end) == (luxingNum(player.general) + luxingNum(player.deputyGeneral))
end

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local room = player.room
  local targets = {}
  for _, move in ipairs(data) do
    if move.from and move.from ~= player and move.moveReason == fk.ReasonDiscard and move.proposer == player and
      not table.contains(targets, move.from) then
      for _, info in ipairs(move.moveInfo) do
        if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
          table.insert(targets, move.from)
          break
        end
      end
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p, player)
  end)
end

luxing:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  trigger_times = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    if targets then
      return #table.filter(targets.unDone, function (p)
        return targetFilter(p, player)
      end) + (event.invoked_times[self.name] or 0)
    else
      return #getTargets(player, data)
    end
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(luxing.name)
  end,
  on_trigger = function(self, event, target, player, data)
    event:setSkillData(self, "cancel_cost", false)
    self:doCost(event, target, player, data)
    event:setSkillData(self, "cancel_cost", false)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    local to
    if targets then
      while #targets.unDone > 0 do
        local p = table.remove(targets.unDone, 1)
        table.insert(targets.done, p)
        if targetFilter(p, player) then
          to = p
          break
        end
      end
    else
      targets = getTargets(player, data)
      if #targets > 0 then
        room:sortByAction(targets)
        to = table.remove(targets, 1)
        event:setSkillData(self, self.name .. ":" .. player.id, { done = { to }, unDone = targets })
      end
    end
    if to then
      local n = #table.filter(player:getCardIds("h"), function (id)
        return Fk:getCardById(id, true):getMark("@@luxing-inhand-turn") > 0
      end)
      if room:askToSkillInvoke(player, {
        skill_name = luxing.name,
        prompt = "#luxing-invoke::"..to.id..":"..n,
      }) then
        event:setCostData(self, { tos = { to }, n = n })
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = event:getCostData(self).n,
      skillName = luxing.name,
    }
  end,

  can_refresh = function (self, event, target, player, data)
    if player:hasSkill(luxing.name, true) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            player.room:setCardMark(Fk:getCardById(info.cardId, true), "@@luxing-inhand-turn", 1)
          end
        end
      end
    end
  end,
})

luxing:addAcquireEffect(function (self, player, is_start, src)
  local room = player.room
  if room:getCurrent() == player then
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              room:setCardMark(Fk:getCardById(info.cardId, true), "@@luxing-inhand-turn", 1)
            end
          end
        end
      end
    end, Player.HistoryTurn)
  end
end)

return luxing
