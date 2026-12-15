
local mingxuan = fk.CreateSkill({
  name = "ofl_mou__mingxuan",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_mou__mingxuan"] = "暝眩",
  [":ofl_mou__mingxuan"] = "锁定技，出牌阶段开始时，你展示任意张花色各不相同的手牌（至少一张），"..
  "并将这些牌交给等量名其他角色各一张，然后这些角色依次选择一项："..
  "1.对你使用一张【杀】，若如此做，你不能再对其发动〖暝眩〗；2.交给你一张牌，然后你摸一张牌。",

  ["#ofl_mou__mingxuan-select"] = "暝眩：选择花色各不相同的手牌，展示并分配给其他角色",
  ["#ofl_mou__mingxuan-give"] = "暝眩：请将这些牌分配给其他角色",
  ["#ofl_mou__mingxuan-slash"] = "暝眩：对 %src 使用一张【杀】，或点“取消”交给其一张牌且其摸一张牌",
  ["#ofl_mou__mingxuan-ask"] = "暝眩：请交给 %src 一张牌",
  ["@[player]ofl_mou__mingxuan"] = "暝眩",

  ["$ofl_mou__mingxuan1"] = "",
  ["$ofl_mou__mingxuan2"] = "",
}

mingxuan:addAuxActiveSkill("#ofl_mou__mingxuan_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    return table.every(selected, function (id)
      return Fk:getCardById(to_select).suit ~= Fk:getCardById(id).suit
    end) and
    #selected < #table.filter(Fk:currentRoom().alive_players, function(p)
      return p ~= player and not table.contains(player:getTableMark("@[player]ofl_mou__mingxuan"), p.id)
    end)
  end,
})

mingxuan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingxuan.name) and player.phase == Player.Play and
      not player:isKongcheng() and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not table.contains(player:getTableMark("@[player]ofl_mou__mingxuan"), p.id)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_mou__mingxuan_active",
      prompt = "#ofl_mou__mingxuan-select",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {}
      dat.cards = { player:getCardIds("h")[1] }
    end
    player:showCards(dat.cards)
    dat.cards = table.filter(dat.cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #dat.cards == 0 then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not table.contains(player:getTableMark("@[player]ofl_mou__mingxuan"), p.id)
    end)
    if #targets == 0 then return end
    local result = room:askToYiji(player, {
      cards = dat.cards,
      targets = targets,
      skill_name = mingxuan.name,
      min_num = #dat.cards,
      max_num = #dat.cards,
      prompt = "#ofl_mou__mingxuan-give",
    })
    if player.dead then return end
    targets = {}
    for pid, ids in pairs(result) do
      if #ids > 0 then
        table.insert(targets, room:getPlayerById(pid))
      end
    end
    room:sortByAction(targets)
    for _, to in ipairs(targets) do
      if player.dead then return end
      if not to.dead then
        local use = room:askToUseCard(to, {
          pattern = "slash",
          skill_name = mingxuan.name,
          prompt = "#ofl_mou__mingxuan-slash:" .. player.id,
          cancelable = true,
          extra_data = {
            bypass_distances = true,
            bypass_times = true,
            must_targets = { player.id },
          }
        })
        if use then
          use.extraUse = true
          room:addTableMark(player, "@[player]ofl_mou__mingxuan", to.id)
          room:useCard(use)
        else
          local card = room:askToCards(to, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = mingxuan.name,
            prompt = "#ofl_mou__mingxuan-ask:" .. player.id,
            cancelable = false,
          })
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, mingxuan.name, nil, false, to)
          if not player.dead then
            player:drawCards(1, mingxuan.name)
          end
        end
      end
    end
  end,
})

mingxuan:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@[player]ofl_mou__mingxuan", 0)
end)

return mingxuan
