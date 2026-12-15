
local jishi = fk.CreateSkill {
  name = "jishic",
  dynamic_desc = function (self, player)
    local all_names = player:getTableMark("@$jishic")
    if #all_names > 0 then
      local str = {}
      for _, name in ipairs(all_names) do
        table.insert(str, "【" .. Fk:translate(name) .. "】")
      end
      return "jishic_inner:" .. table.concat(str, "")
    end
  end,
}

Fk:loadTranslationTable{
  ["jishic"] = "济时",
  [":jishic"] = "每轮每种牌名限一次，你可以弃置一张牌并视为使用一张【桃】。若如此做，本轮你下次以此法使用牌时，失去1点体力。",

  [":jishic_inner"] = "每轮每种牌名限一次，你可以弃置一张牌并视为使用一张{1}。若如此做，本轮你下次以此法使用牌时，失去1点体力。",

  ["#jishic"] = "济时：弃置一张牌并视为使用一张牌，本轮下次以此法使用牌时失去1点体力",
  ["@$jishic"] = "济时",

  ["$jishic1"] = "汉室倾颓，操愿独擎危楼，以庇天下！",
  ["$jishic2"] = "除残去秽，报国济民，以使天下知吾之名！",
}

jishi:addEffect("viewas", {
  prompt = "#jishic",
  pattern = ".|.|.|.|.|basic",
  interaction = function(self, player)
    local all_names = player:getTableMark("@$jishic")
    if table.removeOne(all_names, "slash") then
      local slashes = table.filter(Fk:getAllCardNames("b"), function(name)
        return Fk:cloneCard(name).trueName == "slash"
      end)
      all_names = table.connect(slashes, all_names)
    end
    local names = player:getViewAsCardNames(jishi.name, all_names, nil, player:getTableMark("jishic_used-round"))
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = function (self, player, to_select, selected)
    return #selected < 1 and not player:prohibitDiscard(to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = jishi.name
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    room:addTableMark(player, "jishic_used-round", use.card.name)
    room:throwCard(use.card.fake_subcards, jishi.name, player, player)

    if player:getMark("jishic_used_skill-round") > 0 then
      use.extra_data = use.extra_data or {}
      use.extra_data.jishic = player
    else
      room:setPlayerMark(player, "jishic_used_skill-round", 1)
    end
  end,
  enabled_at_play = function(self, player)
    return not player:isNude() and
      #player:getViewAsCardNames(jishi.name, player:getTableMark("@$jishic"), nil, player:getTableMark("jishic_used-round")) > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and not player:isNude() and
      #player:getViewAsCardNames(jishi.name, player:getTableMark("@$jishic"), nil, player:getTableMark("jishic_used-round")) > 0
  end,
})

jishi:addEffect(fk.CardUsing, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return (data.extra_data or {}).jishic == player and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1)
  end,
})

jishi:addAcquireEffect(function(self, player)
  player.room:setPlayerMark(player, "@$jishic", { "peach" })
end)

jishi:addLoseEffect(function (self, player, isDeath)
  if not isDeath then
    player.room:setPlayerMark(player, "@$jishic", 0)
  end
end)

return jishi
