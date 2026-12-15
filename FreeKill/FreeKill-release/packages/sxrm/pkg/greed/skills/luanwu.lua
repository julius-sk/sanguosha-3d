
local luanwu = fk.CreateSkill {
  name = "sx__luanwu",
}

Fk:loadTranslationTable{
  ["sx__luanwu"] = "乱武",
  [":sx__luanwu"] = "限定技，出牌阶段，你可以令所有其他角色依次选择一项：1.对距离最近的另一名角色使用一张【杀】；2.失去1点体力。"..
  "所有角色结算完成后，你可以视为使用一张无距离次数限制的【杀】。",
}

luanwu:addEffect("active", {
  anim_type = "big",
  prompt = "#ol_ex__luanwu",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(luanwu.name, Player.HistoryRound) == 0
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    for _, target in ipairs(effect.tos) do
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
          pattern = "slash",
          prompt = "#luanwu-use",
          cancelable = true,
          extra_data = {
            exclusive_targets = table.map(luanwu_targets, Util.IdMapper),
            bypass_times = true,
          },
          skill_name = luanwu.name,
        })
        if use then
          use.extraUse = true
          room:useCard(use)
        else
          room:loseHp(target, 1, luanwu.name)
        end
      end
    end
    if player.dead then return end
    room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = luanwu.name,
      prompt = "#ol_ex__luanwu-slash",
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      }
    })
  end,
})

return luanwu
