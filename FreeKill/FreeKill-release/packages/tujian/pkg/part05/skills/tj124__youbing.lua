-- General: 界法正 (tj124__jiefazheng) / Skill: 诱兵
-- 原创实现。判断：
--   * 「第二次成为牌的目标」：在你的回合内，该角色第二次因牌成为目标（同一张牌多次指定只算一次）；
--   * ①：你选一名除该角色外的其他角色 X，X 选择把所有牌交给该角色；不交则该角色与 X 各失去1点体力并各弃置一张牌；
--   * ②：【调虎离山】用本包的 tj__lure_tiger，目标由你选择。
local youbing = fk.CreateSkill {
  name = "tj124__youbing",
}

Fk:loadTranslationTable{
  ["tj124__youbing"] = "诱兵",
  [":tj124__youbing"] = "当一名角色在你的回合内第二次成为牌的目标时，你可以选择一项：1.你可以令一名其他角色选择将所有牌交给该角色，否则该角色与其各失去一点体力并弃置一张牌。2.将一张♥️手牌当【调虎离山】使用。",

  ["#tj124__youbing-invoke"] = "诱兵：%dest 本回合第二次成为牌的目标，你可以选择一项",
  ["tj124__youbing_give"] = "令一名其他角色交出所有牌",
  ["tj124__youbing_lure"] = "将一张♥手牌当【调虎离山】使用",
  ["#tj124__youbing-choose"] = "诱兵：选择一名其他角色，其须将所有牌交给 %dest，否则二人各失去1点体力并弃置一张牌",
  ["tj124__youbing_all"] = "将所有牌交给 %dest",
  ["tj124__youbing_refuse"] = "不交（你与 %dest 各失去1点体力并弃置一张牌）",
  ["#tj124__youbing-lure"] = "诱兵：将一张♥手牌当【调虎离山】使用",
}

youbing:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(youbing.name) or player.room.current ~= player or target.dead then return false end
    local room = player.room
    local n = 0
    local seen = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
      if table.contains(e.data.tos, target) and not seen[e.id] then
        seen[e.id] = true
        n = n + 1
      end
    end, Player.HistoryTurn)
    return n == 2
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if table.find(room.alive_players, function(p) return p ~= player and p ~= target end) then
      table.insert(choices, "tj124__youbing_give")
    end
    if table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).suit == Card.Heart end) and
      Fk.all_card_types["tj__lure_tiger"] then
      table.insert(choices, "tj124__youbing_lure")
    end
    if #choices == 0 then return false end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = youbing.name,
      prompt = "#tj124__youbing-invoke::" .. target.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "tj124__youbing_give" then
      local x = room:askToChoosePlayers(player, {
        targets = table.filter(room.alive_players, function(p) return p ~= player and p ~= target end),
        min_num = 1,
        max_num = 1,
        skill_name = youbing.name,
        prompt = "#tj124__youbing-choose::" .. target.id,
        cancelable = false,
      })[1]
      if not x then return end
      local c = room:askToChoice(x, {
        choices = { "tj124__youbing_all::" .. target.id, "tj124__youbing_refuse::" .. target.id },
        skill_name = youbing.name,
      })
      if c:startsWith("tj124__youbing_all") and not x:isNude() then
        room:moveCardTo(x:getCardIds("he"), Card.PlayerHand, target, fk.ReasonGive, youbing.name, nil, false, x)
      else
        for _, p in ipairs{ target, x } do
          if not p.dead then room:loseHp(p, 1, youbing.name) end
        end
        for _, p in ipairs{ target, x } do
          if not p.dead and not p:isNude() then
            room:askToDiscard(p, { min_num = 1, max_num = 1, include_equip = true, skill_name = youbing.name,
              cancelable = false })
          end
        end
      end
    else
      room:askToUseVirtualCard(player, {
        name = "tj__lure_tiger",
        skill_name = youbing.name,
        prompt = "#tj124__youbing-lure",
        cancelable = true,
        card_filter = { n = 1, pattern = ".|.|heart|hand" },
      })
    end
  end,
})

-- AI：只在「拒交就会致死」时用①：该角色是敌人且只剩 1 体力→点一名体力≥2 的友方；该角色是友方（体力≥2）→点一名只剩 1 体力的敌人
--     （其要么把牌全交给友方，要么自己死）。②【调虎离山】只是一换一摸牌且会把目标移出本回合，电脑不用。
--     被点名的角色：该角色是友方就交出所有牌；否则体力≥2 时拒交，只剩 1 体力才交。
local function youbingX(ai, target)
  local best
  for _, p in ipairs(ai.room.alive_players) do
    if p ~= ai.player and p ~= target then
      local ok = ai:isEnemy(target) and target.hp == 1 and ai:isFriend(p) and p.hp >= 2 or
        ai:isFriend(target) and target.hp >= 2 and ai:isEnemy(p) and p.hp == 1 and not p:isNude()
      if ok and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
  end
  return best
end

youbing:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, c in ipairs(choices) do
      if c:startsWith("tj124__youbing_all") then -- 被点名的角色
        local target = ai.room:getPlayerById(tonumber(c:split(":")[3]))
        local refuse = table.find(choices, function(s) return s:startsWith("tj124__youbing_refuse") end)
        if target and ai:isFriend(target) then return { c }, 1 end
        if ai.player.hp >= 2 then return { refuse }, 1 end
        return { c }, 1
      end
    end
    local prompt = ai.data[6]
    if prompt and table.contains(choices, "tj124__youbing_give") then
      local target = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
      if target and youbingX(ai, target) then return { "tj124__youbing_give" }, 1 end
    end
    return { "Cancel" }, 0
  end,
})

youbing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local target = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    local x = target and youbingX(ai, target)
    if x and table.contains(ai:getEnabledTargets(), x) then return { x }, 1 end
    -- 不可取消：没想好就点体力最低的敌人
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if not ai:isFriend(p) and (not best or p.hp < best.hp) then best = p end
    end
    return { best or ai:getEnabledTargets()[1] }, 0
  end,
})

return youbing
