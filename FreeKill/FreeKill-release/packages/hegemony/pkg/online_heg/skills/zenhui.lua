
local zenhui = fk.CreateSkill {
  name = "ol_heg__zenhui",
}

Fk:loadTranslationTable{
  ["ol_heg__zenhui"] = "谮毁",
  [":ol_heg__zenhui"] = "出牌阶段限一次，你可以将一张黑色手牌交给一名其他角色，其与你选择的另一名角色拼点："..
  "若双方拼点牌点数之和大于等于13，没赢的角色失去1点体力。",

  ["#ol_heg__zenhui"] = "谮毁：将一张黑色手牌交给一名角色，再选择另一名角色与其拼点",
  ["#ol_heg__zenhui-choose"] = "谮毁：选择另一名角色与 %dest 拼点",

  ["$ol_heg__zenhui1"] = "",
  ["$ol_heg__zenhui2"] = "",
}

zenhui:addEffect("active", {
  anim_type = "control",
  prompt = "#ol_heg__zenhui",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zenhui.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).color == Card.Black and
      table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, zenhui.name, nil, false, player)
    if player.dead or target.dead then return end
    local targets = table.filter(room:getOtherPlayers(target, false), function (p)
      return target:canPindian(p)
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#ol_heg__zenhui-choose::"..target.id,
      skill_name = zenhui.name,
      cancelable = false,
    })[1]
    local pindian = target:pindian({ to }, zenhui.name)
    local n = 0
    if pindian.fromCard then
      n = pindian.fromCard.number
    end
    if pindian.results[to].toCard then
      n = n + pindian.results[to].toCard.number
    end
    if n >= 13 then
      targets = { target, to }
      room:sortByAction(targets)
      for _, p in ipairs(targets) do
        if pindian.results[to].winner ~= p and not p.dead then
          room:loseHp(p, 1, zenhui.name)
        end
      end
    end
  end,
})

return zenhui
