
local huaxiu = fk.CreateSkill {
  name = "huaxiu",
}

Fk:loadTranslationTable{
  ["huaxiu"] = "化朽",
  [":huaxiu"] = "出牌阶段限一次，你可以将一种〖藏巧〗装备牌效果修改为下述对应牌直到你下回合开始："..
  "<a href=':soul__crossbow'>【魂·诸葛连弩】</a>、"..
  "<a href=':soul__eight_diagram'>【魂·八卦阵】</a>、"..
  "<a href=':lingling_horse'>【軨軨】</a>。",

  ["#huaxiu"] = "化朽：将【%arg】效果修改为【%arg2】",
  ["@huaxiu"] = "化朽",
}

local mapper = {
  broken_halberd = "soul__crossbow",
  women_dress = "soul__eight_diagram",
  inferior_horse = "lingling_horse",
}

huaxiu:addEffect("active", {
  anim_type = "control",
  prompt = function (self, player, selected_cards, selected_targets)
    return "#huaxiu:::"..self.interaction.data..":"..mapper[self.interaction.data]
  end,
  card_num = 0,
  target_num = 0,
  interaction = function (self, player)
    local all_choices = { "broken_halberd", "women_dress", "inferior_horse" }
    local record = Fk:currentRoom():getBanner("huaxiu") or {}
    local choices = table.filter(all_choices, function (name)
      return not record[name]
    end)
    return UI.CardNameBox { choices = choices, all_choices = all_choices }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(huaxiu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = self.interaction.data
    local banner = room:getBanner(huaxiu.name) or {}
    banner[choice] = player
    room:setBanner(huaxiu.name, banner)
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = choice,
      toast = true,
    }
    room:setPlayerMark(player, "@huaxiu", choice) -- 只记一个吧
    local skill = "#"..mapper[choice].."_skill"
    if not room:hasSkill(skill) then room:addSkill(skill) end
    local card
    for _, p in ipairs(room.players) do
      -- 在装备区的重新赋技能
      for _, c in ipairs(p.player_cards[2]) do
        card = Fk:getCardById(c) --[[@as EquipCard]]
        if card.name == choice then
          card:onUninstall(room, player)
          card:onInstall(room, player)
        end
      end
    end
  end,
})

huaxiu:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.room:getBanner(huaxiu.name) and player:getMark("@huaxiu") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local banner = room:getBanner(huaxiu.name)
    for k, v in pairs(banner) do
      if v == player then
        banner[k] = nil
        room:setPlayerMark(player, "@huaxiu", 0)
      end
    end
    room:setBanner(huaxiu.name, next(banner) and banner or nil)
  end,
})

return huaxiu
