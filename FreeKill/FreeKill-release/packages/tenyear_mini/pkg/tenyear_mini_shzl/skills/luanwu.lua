
local luanwu = fk.CreateSkill {
  name = "ty_m__luanwu",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["ty_m__luanwu"] = "乱武",
  [":ty_m__luanwu"] = "限定技，出牌阶段，你可以选择所有其他角色，这些角色各需对距离最近的另一名角色使用一张【杀】，"..
  "否则失去1点体力且你可以弃置其一张牌。所有角色结算完毕后，你获得因此使用的【杀】。",

  ["#ty_m__luanwu"] = "乱武：令所有其他角色选择：对距离最近的角色使用【杀】，或失去1点体力且你可以弃置其一张牌",
  ["#ty_m__luanwu-use"] = "乱武：对距离最近的一名角色使用【杀】，否则失去1点体力且 %src 可以弃置你一张牌",
  ["#ty_m__luanwu-discard"] = "乱武：是否弃置 %dest 一张牌？",

  ["$ty_m__luanwu1"] = "",
  ["$ty_m__luanwu2"] = "",
}

luanwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ty_m__luanwu",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(luanwu.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = {}
    for _, target in ipairs(room:getOtherPlayers(player)) do
      if not target.dead then
        local other_players = table.filter(room:getOtherPlayers(target, false), function(p)
          return not p:isRemoved()
        end)
        local luanwu_targets = table.filter(other_players, function(p2)
          return table.every(other_players, function(p1)
            return target:distanceTo(p1) >= target:distanceTo(p2)
          end)
        end)
        local use = room:askToUseCard(target, {
          skill_name = luanwu.name,
          pattern = "slash",
          prompt = "#ty_m__luanwu-use:" .. player.id,
          cancelable = true,
          extra_data = {
            exclusive_targets = table.map(luanwu_targets, Util.IdMapper),
            bypass_times = true,
          }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
          if use then
            table.insert(cards, Card:getIdList(use.card))
          end
        else
          room:loseHp(target, 1, luanwu.name)
          if not player.dead and not target:isNude() and
            room:askToSkillInvoke(player, {
              skill_name = luanwu.name,
              prompt = "#ty_m__luanwu-discard::"..target.id,
            }) then
            local id = room:askToChooseCard(player, {
              target = target,
              flag = "he",
              skill_name = luanwu.name,
            })
            room:throwCard(id, luanwu.name, target, player)
          end
        end
      end
    end
    if player.dead then return end
    cards = table.filter(cards, function (id)
      return table.contains(room.discard_pile, id)
    end)
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, luanwu.name, nil, true, player)
    end
  end,
})

return luanwu