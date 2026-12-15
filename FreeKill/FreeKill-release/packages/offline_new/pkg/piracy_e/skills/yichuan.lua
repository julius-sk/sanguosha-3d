
local yichuan = fk.CreateSkill {
  name = "yichuan",
}

Fk:loadTranslationTable{
  ["yichuan"] = "驿传",
  [":yichuan"] = "出牌阶段限一次，你可以声明一种牌类型，所有其他角色同时选择是否交给你任意张此类型的牌，不执行的角色不能响应一号位使用牌直到游戏结束。",

  ["#yichuan"] = "驿传：选择一种类型，所有其他角色同时选择是否交给你任意张此类型的牌",
  ["#yichuan-give"] = "驿传：交给 %src 任意张%arg，否则本局游戏不能响应一号位使用牌！",
}

yichuan:addEffect("active", {
  anim_type = "control",
  prompt = "#yichuan",
  card_num = 0,
  target_num = 0,
  interaction = UI.ComboBox { choices = { "basic", "trick", "equip" } },
  can_use = function(self, player)
    return player:usedSkillTimes(yichuan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local result = room:askToJointCards(player, {
      players = room:getOtherPlayers(player),
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = yichuan.name,
      cancelable = true,
      pattern = ".|.|.|.|.|"..self.interaction.data,
      prompt = "#yichuan-give:"..player.id.."::"..self.interaction.data,
    })
    local banner = room:getBanner(yichuan.name) or {}
    local moves, max = {}, 0
    for p, ids in pairs(result) do
      if #ids == 0 then
        table.insertIfNeed(banner, p)
      else
        max = math.max(max, #ids)
        table.insert(moves, {
          from = p,
          to = player,
          ids = ids,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonGive,
          skillName = yichuan.name,
          moveVisible = false,
          proposer = p,
        })
      end
    end
    room:setBanner(yichuan.name, banner)
    if #moves > 0 then
      room:moveCards(table.unpack(moves))
    end
    if player:hasSkill("xiuhua") then
      player:broadcastSkillInvoke("xiuhua")
      room:notifySkillInvoked(player, "xiuhua", "drawcard")
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = "xiuhua",
      }
      if not player.dead then
        player:drawCards(3, "xiuhua")
      end
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if max > 0 and #(result[p] or {}) == max and not p.dead then
          room:recover{
            who = p,
            num = 1,
            recoverBy = player,
            skillName = "xiuhua",
          }
          if not p.dead then
            p:drawCards(3, "xiuhua")
          end
        end
      end
    end
  end,
})

yichuan:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.seat == 1 and
      player.room:getBanner(yichuan.name)
  end,
  on_refresh = function(self, event, target, player, data)
    for _, p in ipairs(player.room:getBanner(yichuan.name)) do
      data:setDisresponsive(p)
    end
  end,
})

return yichuan
