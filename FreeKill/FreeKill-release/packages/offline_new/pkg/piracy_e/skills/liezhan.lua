
local liezhan = fk.CreateSkill {
  name = "liezhan",
}

Fk:loadTranslationTable{
  ["liezhan"] = "烈瞻",
  [":liezhan"] = "你可以将一张女将牌当无距离和次数限制的基本牌或普通锦囊牌使用，然后摸两张牌。",

  ["#liezhan"] = "烈瞻：将一张女将牌当无距离次数限制的基本牌或普通锦囊牌使用，然后摸两张牌",
  ["#liezhan-remove"] = "烈瞻：选择移去的武将",
}

liezhan:addEffect("viewas", {
  prompt = "#liezhan",
  pattern = ".|.|.|.|.|basic,trick",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(liezhan.name, all_names, nil, {}, { bypass_distances = true, bypass_times = true })
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 or Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = liezhan.name
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    local general = room:askToChooseGeneral(player, {
      generals = player:getTableMark("@&rongbian"),
      n = 1,
      no_convert = true,
      prompt = "#liezhan-remove",
    })
    room:removeTableMark(player, "@&rongbian", general)
    for _, s in ipairs(Fk.generals[general]:getSkillNameList()) do
      if room:removeTableMark(player, "rongbian_skills", s) then
        room:handleAddLoseSkills(player, "-"..s)
        break
      end
    end
  end,
  after_use = function (self, player, use)
    if not player.dead then
      player:drawCards(2, liezhan.name)
    end
  end,
  enabled_at_play = function (self, player)
    return #player:getTableMark("@&rongbian") > 0
  end,
  enabled_at_response = function (self, player, response)
    return not response and #player:getTableMark("@&rongbian") > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getTableMark("@&rongbian") > 0
  end,
})

liezhan:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(card.skillNames, liezhan.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, liezhan.name)
  end,
})

return liezhan
