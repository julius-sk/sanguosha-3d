
local faen = fk.CreateSkill {
  name = "m_shi__faen",
  max_branches_use_time = {
    ["draw"] = {
      [Player.HistoryTurn] = 2
    },
  },
}

Fk:loadTranslationTable{
  ["m_shi__faen"] = "法恩",
  [":m_shi__faen"] = "每回合限两次，有角色使用牌时，若上一张牌的使用者为你，你可以令其执行一项：1.摸一张牌；2.弃置一张牌。"..
  "若如此做，本回合下一名使用牌的角色将额外执行另一项。",

  ["#m_shi__faen-invoke"] = "法恩：你可以令 %dest 执行一项",
  ["@m_shi__faen-turn"] = "法恩",

  ["$m_shi__faen1"] = "仁所不及者诛死，逮死者当以刑杀。",
  ["$m_shi__faen2"] = "唯敬五刑，方成三德，是以辅政惩恶也。",
  ["$m_shi__faen3"] = "今法有重体之德，然亦有轻命之弊。",
  ["$m_shi__faen4"] = "当今军事未罢，修法当再择良机！",
}

faen:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(faen.name) and not target.dead then
      if data.extra_data and data.extra_data.m_shi__faen and data.extra_data.m_shi__faen[player] then
        return true
      end
      if faen:withinBranchTimesLimit(player, "draw", Player.HistoryTurn) then
        local last
        player.room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
          if e.data ~= data then
            last = e.data.from
            return true
          end
        end, 0)
        return last == player
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local result = {}
    if data.extra_data and data.extra_data.m_shi__faen and data.extra_data.m_shi__faen[player] then
      table.insert(result, data.extra_data.m_shi__faen[player])
    end
    if faen:withinBranchTimesLimit(player, "draw", Player.HistoryTurn) then
      local last
      room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
        if e.data ~= data then
          last = e.data.from
          return true
        end
      end, 0)
      if last == player then
        local choices = { "draw1" }
        if not target:isNude() then
          table.insert(choices, "discard1")
        end
        local choice = room:askToChoice(player, {
          skill_name = faen.name,
          prompt = "#m_shi__faen-invoke::"..target.id,
          choices = choices,
          cancelable = true,
        })
        if choice ~= "Cancel" then
          room:setPlayerMark(player, "@m_shi__faen-turn", choice == "draw1" and "discard_card" or "draw_card")
          player:addSkillBranchUseHistory(faen.name, "draw", 1)
          table.insert(result, 1, choice)
        end
      end
    end
    if #result > 0 then
      event:setCostData(self, { tos = { target }, choices = result })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choices
    for _, choice in ipairs(choices) do
      if target.dead then return end
      if choice == "draw1" then
        target:drawCards(1, faen.name)
      else
        room:askToDiscard(target, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = faen.name,
          cancelable = false,
        })
      end
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return player:getMark("@m_shi__faen-turn") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.m_shi__faen = data.extra_data.m_shi__faen or {}
    data.extra_data.m_shi__faen[player] = player:getMark("@m_shi__faen-turn")
    player.room:setPlayerMark(player, "@m_shi__faen-turn", 0)
  end,
})

return faen
