-- General: 刘协 (tj307__liuxie) / Skill: 天意
-- original
local tianyi = fk.CreateSkill {
  name = "tj307__tianyi",
}

Fk:loadTranslationTable{
  ["tj307__tianyi"] = "天意",
  [":tj307__tianyi"] = "有角色拼点时你猜测拼点赢的一方，猜对获得两张拼点牌。",
  ["#tj307__tianyi-guess"] = "天意：猜测 %src 与 %dest 拼点赢的一方，猜对则获得两张拼点牌",
  ["tj307__tianyi_from"] = "拼点发起者赢",
  ["tj307__tianyi_to"] = "拼点目标赢",
  ["tj307__tianyi_none"] = "无人赢",
  ["#tj307__tianyi_guess"] = "%from 猜测：%arg",
}

tianyi:addEffect(fk.StartPindian, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tianyi.name) and data.from and #data.tos > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.tj307__tianyi = data.extra_data.tj307__tianyi or {}
    local guess = {}
    for _, to in ipairs(data.tos) do
      local choice = room:askToChoice(player, {
        choices = { "tj307__tianyi_from", "tj307__tianyi_to", "tj307__tianyi_none" },
        skill_name = tianyi.name,
        prompt = "#tj307__tianyi-guess:" .. data.from.id .. ":" .. to.id,
      })
      guess[to.id] = choice
      room:sendLog{
        type = "#tj307__tianyi_guess",
        from = player.id,
        arg = choice,
        toast = true,
      }
    end
    data.extra_data.tj307__tianyi[player.id] = guess
  end,
})

tianyi:addEffect(fk.PindianFinished, {
  is_delay_effect = true,
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player.dead or not (data.extra_data and data.extra_data.tj307__tianyi and
      data.extra_data.tj307__tianyi[player.id]) then return false end
    local guess = data.extra_data.tj307__tianyi[player.id]
    for _, to in ipairs(data.tos) do
      local result = data.results[to]
      if result and guess[to.id] then
        local real = "tj307__tianyi_none"
        if result.winner == data.from then
          real = "tj307__tianyi_from"
        elseif result.winner == to then
          real = "tj307__tianyi_to"
        end
        if real == guess[to.id] then return true end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local guess = data.extra_data.tj307__tianyi[player.id]
    local ids = {}
    for _, to in ipairs(data.tos) do
      local result = data.results[to]
      if result and guess[to.id] then
        local real = "tj307__tianyi_none"
        if result.winner == data.from then
          real = "tj307__tianyi_from"
        elseif result.winner == to then
          real = "tj307__tianyi_to"
        end
        if real == guess[to.id] then
          for _, c in ipairs({ data.fromCard, result.toCard }) do
            local id = c and c:getEffectiveId()
            if id and room:getCardArea(id) == Card.Processing then
              table.insertIfNeed(ids, id)
            end
          end
        end
      end
    end
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, tianyi.name)
    end
  end,
})

return tianyi
