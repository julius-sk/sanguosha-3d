
local jianji = fk.CreateSkill {
  name = "ofl_shi__jianji",
}

Fk:loadTranslationTable{
  ["ofl_shi__jianji"] = "间计",
  [":ofl_shi__jianji"] = "出牌阶段，你可以摸一张牌，然后令两名本回合未因此选择过的角色拼点，"..
  "赢的角色视为对没赢的角色使用一张【杀】，若此牌没有造成伤害，你可以对这些角色造成1点伤害。",

  ["#ofl_shi__jianji"] = "间计：摸一张牌，然后令两名角色拼点",
  ["#ofl_shi__jianji-choose"] = "间计：令两名角色拼点，赢者视为对没赢者使用【杀】",
  ["#ofl_shi__jianji-damage"] = "间计：你可以对这些角色造成1点伤害",

  ["$ofl_shi__jianji1"] = "二者合则兵强，二者分则势弱。",
  ["$ofl_shi__jianji2"] = "如此刘吕皆擒，徐州亦得也。",
  ["$ofl_shi__jianji3"] = "此二者非牢不可破，只需以粮间之。",
}

jianji:addAuxActiveSkill("#ofl_shi__jianji_active", {
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if not table.contains(player:getTableMark("ofl_shi__jianji-turn"), to_select) then
      if #selected == 0 then
        return not to_select:isKongcheng()
      elseif #selected == 1 then
        return selected[1]:canPindian(to_select)
      end
    end
  end,
})

jianji:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl_shi__jianji",
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if not table.contains(player:getTableMark("ofl_shi__jianji-turn"), p) then
        for _, q in ipairs(Fk:currentRoom().alive_players) do
          if p ~= q and not table.contains(player:getTableMark("ofl_shi__jianji-turn"), q) then
            if p:canPindian(q, p == player, q == player) or q:canPindian(p, q == player, p == player) then
              return true
            end
          end
        end
      end
    end
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    player:drawCards(1, jianji.name)
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return not table.contains(player:getTableMark("ofl_shi__jianji-turn"), p) and
        table.find(room:getAlivePlayers(false), function (q)
          return p ~= q and (p:canPindian(q) or q:canPindian(p))
        end) ~= nil
    end)
    if #targets < 2 then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_shi__jianji_active",
      prompt = "#ofl_shi__jianji-choose",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {}
      for _, p in ipairs(targets) do
        local p2 = table.find(targets, function (q)
          return p ~= q and p:canPindian(q)
        end)
        if p2 then
          dat = { p, p2 }
          break
        end
      end
    end
    targets = dat.targets
    local mark = player:getTableMark("ofl_shi__jianji-turn")
    table.insertTableIfNeed(mark, targets)
    room:setPlayerMark(player, "ofl_shi__jianji-turn", mark)
    local pindian = targets[1]:pindian({ targets[2] }, jianji.name)
    if player.dead then return end
    local winner = pindian.results[targets[2]].winner
    if winner == nil then return end
    local to = winner == targets[1] and targets[2] or targets[1]
    if winner.dead or to.dead then return end
    local use = room:useVirtualCard("slash", nil, winner, to, jianji.name, true)
    if use then
      if player.dead or use.damageDealt then return end
      targets = table.filter(targets, function (p)
        return not p.dead
      end)
      if #targets > 0 then
        local tos = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = #targets,
          prompt = "#ofl_shi__jianji-damage",
          skill_name = jianji.name,
          cancelable = true,
        })
        if #tos > 0 then
          room:sortByAction(tos)
          for _, p in ipairs(tos) do
            if not p.dead then
              room:damage{
                from = player,
                to = p,
                damage = 1,
                skillName = jianji.name,
              }
            end
          end
        end
      end
    end
  end
})

return jianji
