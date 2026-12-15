local jingji = fk.CreateSkill {
  name = "horse__jingji",
}

Fk:loadTranslationTable{
  ["horse__jingji"] = "竞激",
  [":horse__jingji"] = "你可以将“赛马”当以下类别的牌使用：<br>"..
  "基本牌，此牌数值+1；<br>普通锦囊牌，摸一张牌；<br>装备牌，可以置入任一装备栏，同时视为-1和+1马。<br>"..
  "你可以移去一张“赛马”，发动其武将牌上的第一个技能。",

  ["#horse__jingji"] = "竞激：移去一张“赛马”，视为使用基本牌（数值+1）/普通锦囊牌（并摸一张牌）/【赛马】装备（±1马）",
}

local function setFangke(player, is_start, is_death)
  local room = player.room
  local skills = {}
  for _, g in ipairs(player:getTableMark("@&horse__tuanlian")) do
    local general = Fk.generals[g]
    if #general:getSkillNameList() > 0 then
      local skill = Fk.skill_skels[general:getSkillNameList()[1]]
      if not (player:hasSkill(skill.name, true) and not player:isFakeSkill(Fk.skills[skill.name])) then
        table.insertIfNeed(skills, skill.name)
      end
    end
  end
  local fangke_skills = player:getTableMark("horse__jingji_skills")
  if #fangke_skills > 0 then
    for _, skill in ipairs(fangke_skills) do
      if not table.contains(skills, skill) then
        player:loseFakeSkill(skill)
        Fk.skill_skels[skill]:onLose(player, is_death)
      end
    end
  end
  if #skills > 0 then
    for _, skill in ipairs(skills) do
      if not table.contains(fangke_skills, skill) then
        player:addFakeSkill(skill)
        player:prelightSkill(skill, true)
        Fk.skill_skels[skill]:onAcquire(player, is_start)
      end
    end
  end
  room:setPlayerMark(player, "horse__jingji_skills", skills)
end

jingji:addEffect("viewas", {
  pattern = ".",
  prompt = "#horse__jingji",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    table.insertTable(all_names, {
      "weapon__racing_horse",
      "armor__racing_horse",
      "offensive_horse__racing_horse",
      "defensive_horse__racing_horse",
      "treasure__racing_horse",
    })
    local names = player:getViewAsCardNames(jingji.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = jingji.name
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    local general = room:askToChooseGeneral(player, {
      generals = player:getTableMark("@&horse__tuanlian"),
      n = 1,
      no_convert = true,
    })
    room:removeTableMark(player, "@&horse__tuanlian", general)
    setFangke(player)
    if use.card.type == Card.TypeBasic then
      room:returnToGeneralPile({ general })
    elseif use.card.type == Card.TypeTrick then
      player:drawCards(1, jingji.name)
      room:returnToGeneralPile({ general })
    elseif use.card.type == Card.TypeEquip then
      local card = room:printCard(self.interaction.data)
      room:setCardMark(card, MarkEnum.DestructOutEquip, 1)
      room:setCardMark(card, jingji.name, general)
      use.card = card
    end
  end,
  enabled_at_play = function(self, player)
    return #player:getTableMark("@&horse__tuanlian") > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getTableMark("@&horse__tuanlian") > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getTableMark("@&horse__tuanlian") > 0
  end,
})

jingji:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, jingji.name) and data.card.type == Card.TypeBasic
  end,
  on_refresh = function(self, event, target, player, data)
    if data.card.is_damage_card then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif data.card.name == "peach" then
      data.additionalRecover = (data.additionalRecover or 0) + 1
    elseif data.card.name == "analeptic" then
      if data.extra_data and data.extra_data.analepticRecover then
        data.additionalRecover = (data.additionalRecover or 0) + 1
      else
        data.extra_data = data.extra_data or {}
        data.extra_data.additionalDrank = (data.extra_data.additionalDrank or 0) + 1
      end
    end
  end,
})

jingji:addEffect(fk.SkillEffect, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("horse__jingji_skills"), data.skill:getSkeleton().name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, g in ipairs(player:getTableMark("@&horse__tuanlian")) do
      if (Fk.generals[g]:getSkillNameList())[1] == data.skill:getSkeleton().name then
        room:removeTableMark(player, "@&horse__tuanlian", g)
        room:returnToGeneralPile({ g })
        setFangke(player)
        return
      end
    end
  end,
})

jingji:addAcquireEffect(function (self, player, is_start)
  setFangke(player, is_start, false)
end)
jingji:addLoseEffect(function (self, player, is_death)
  setFangke(player, false, is_death)
end)

jingji:addEffect(fk.EventAcquireSkill, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("horse__jingji_skills"), data.skill.name)
  end,
  on_refresh = function (self, event, target, player, data)
    setFangke(player)
  end,
})

return jingji
