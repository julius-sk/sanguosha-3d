
local zhenguan = fk.CreateSkill {
  name = "zhenguan",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["zhenguan"] = "贞观",
  [":zhenguan"] = "主公技，每轮开始和结束时，你令每种势力的一名其他角色摸一张牌，你摸X张牌（X为场上势力数）。",

  ["#zhenguan-choose"] = "贞观：令每种势力的一名其他角色摸一张牌，你摸势力数张牌",
  ["#zhenguan_active"] = "贞观",
}

zhenguan:addAuxActiveSkill("#zhenguan_active", {
  card_num = 0,
  target_num = function (self, player)
    local kingdoms = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p ~= player then
        table.insertIfNeed(kingdoms, p.kingdom)
      end
    end
    return #kingdoms
  end,
  target_filter = function (self, player, to_select, selected)
    return to_select ~= player and
      not table.find(selected, function (p)
        return to_select.kingdom == p.kingdom
      end)
  end,
})

---@type TrigSkelSpec<RoundFunc>
local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenguan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local kingdoms = {}
    local num = 0
    for _, p in ipairs(room.alive_players) do
      if kingdoms[p.kingdom] == player then
        kingdoms[p.kingdom] = p
      elseif kingdoms[p.kingdom] == nil then
        num = num + 1
        kingdoms[p.kingdom] = p
      end
    end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#zhenguan_active",
      prompt = "#zhenguan-choose",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {}
      dat.targets = {}
      for _, t in pairs(kingdoms) do
        if t ~= player then
          table.insert(dat.targets, t)
        end
      end
    end
    room:sortByAction(dat.targets)
    for _, p in ipairs(dat.targets) do
      if not p.dead then
        p:drawCards(1, zhenguan.name)
      end
    end
    if not player.dead then
      player:drawCards(num, zhenguan.name)
    end
  end,
}
zhenguan:addEffect(fk.RoundStart, spec)
zhenguan:addEffect(fk.RoundEnd, spec)

return zhenguan
