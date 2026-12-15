
local guxuan = fk.CreateSkill{
  name = "ofl__guxuan",
}

Fk:loadTranslationTable{
  ["ofl__guxuan"] = "孤悬",
  [":ofl__guxuan"] = "当你成为其他角色使用锦囊牌的目标后，你可以弃置一个区域内的所有牌，然后弃置至多等量名角色对应区域内各一张牌。",

  ["#ofl__guxuan-choice"] = "孤悬：你可以弃置一个区域所有牌，然后弃置至多等量名角色对应区域各一张牌",
  ["#ofl__guxuan-choose"] = "孤悬：选择至多%arg名角色，弃置这些角色的%arg2各一张牌",

  ["$ofl__guxuan1"] = "人间万苦不可净，唯以天水濯我心。",
  ["$ofl__guxuan2"] = "秉身以化天瀑，独心力净苍天！",
}

local mapper = {
  ["$Hand"] = "h",
  ["$Equip"] = "e",
  ["$Judge"] = "j",
}

guxuan:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guxuan.name) and
      data.card.type == Card.TypeTrick and data.from and data.from ~= player and
      not player:isAllNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    for _, area in ipairs({ "$Hand", "$Equip", "$Judge" }) do
      if table.find(player:getCardIds(mapper[area]), function (id)
        return not player:prohibitDiscard(id)
      end) then
        table.insert(choices, area)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "$Hand", "$Equip", "$Judge" },
      skill_name = guxuan.name,
      prompt = "#ofl__guxuan-choice",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local area = mapper[choice]
    local cards = table.filter(player:getCardIds(area), function(id)
      return not player:prohibitDiscard(id)
    end)
    room:throwCard(cards, guxuan.name, player, player)
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(false), function(p)
      return #p:getCardIds(area) > 0
    end)
    if not table.find(player:getCardIds(area), function(id)
      return not player:prohibitDiscard(id)
    end) then
      table.removeOne(targets, player)
    end
    if #targets == 0 then return end
    targets = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #cards,
      targets = targets,
      skill_name = guxuan.name,
      prompt = "#ofl__guxuan-choose:::" .. #cards .. ":" .. choice,
      cancelable = true,
    })
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if player.dead then return end
      if #p:getCardIds(area) > 0 then
        cards = {}
        if p == player then
          cards = table.filter(player:getCardIds(area), function (id)
            return not player:prohibitDiscard(id)
          end)
          if #cards > 0 then
            cards = room:askToCards(player, {
              min_num = 1,
              max_num = 1,
              include_equip = true,
              skill_name = guxuan.name,
              pattern = tostring(Exppattern{ id = cards }),
              cancelable = false,
              expand_pile = area == "j" and player:getCardIds("j") or {},
            })
          end
        else
          cards = room:askToChooseCard(player, {
            target = p,
            flag = area,
            skill_name = guxuan.name,
          })
        end
        room:throwCard(cards, guxuan.name, p, player)
      end
    end
  end,
})

return guxuan
