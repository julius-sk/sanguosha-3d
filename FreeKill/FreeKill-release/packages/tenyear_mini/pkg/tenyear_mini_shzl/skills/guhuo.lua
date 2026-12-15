
local guhuo = fk.CreateSkill{
  name = "ty_m__guhuo",
  related_skills = { "chanyuan" },
}

Fk:loadTranslationTable{
  ["ty_m__guhuo"] = "蛊惑",
  [":ty_m__guhuo"] = "每回合每种牌名限一次，你可以扣置一张手牌当任意一张基本牌或普通锦囊牌使用或打出。"..
  "使用此牌前，令所有其他角色依次选择是否质疑，若有角色质疑则翻开此牌："..
  "若为假，则此牌作废，此技能本回合失效，若假牌为红色则你摸一张牌；若为真，则质疑你的角色获得〖缠怨〗。",

  ["#ty_m__guhuo"] = "蛊惑：扣置一张手牌并声明一种基本牌或普通锦囊牌，若无人质疑，则按牌名使用或打出",

  ["$ty_m__guhuo1"] = "",
  ["$ty_m__guhuo2"] = "",
}

guhuo:addEffect("viewas", {
  pattern = ".",
  prompt = "#ty_m__guhuo",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(guhuo.name, all_names, {}, player:getTableMark("ty_m__guhuo-turn"))
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addFakeSubcards(cards)
    card.skillName = guhuo.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:addTableMark(player, "ty_m__guhuo-turn", use.card.trueName)
    local cards = use.card.fake_subcards
    local card_id = cards[1]
    room:moveCardTo(cards, Card.Processing, nil, fk.ReasonPut, guhuo.name, nil, false, player)
    if #use.tos > 0 and not use.noIndicate then
      room:sendLog{
        type = "#guhuo_use",
        from = player.id,
        to = table.map(use.tos, Util.IdMapper),
        arg = use.card.name,
        arg2 = guhuo.name
      }
      room:doIndicate(player, use.tos)
    else
      room:sendLog{
        type = "#guhuo_no_target",
        from = player.id,
        arg = use.card.name,
        arg2 = guhuo.name,
      }
    end

    local canuse = true
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p:hasSkill("chanyuan") and p:isAlive() then
        local choice = room:askToChoice(p, {
          choices = {"noquestion", "question"},
          skill_name = guhuo.name,
          prompt = "#guhuo-ask::"..player.id..":"..use.card.name,
        })
        room:sendLog{
          type = "#Choice",
          from = p.id,
          arg = choice,
          toast = true,
        }
        if choice ~= "noquestion" then
          player:showCards(card_id)
          if use.card.name == Fk:getCardById(card_id).name then
            room:setCardEmotion(card_id, "judgegood")
            room:handleAddLoseSkills(p, "chanyuan")
          else
          room:setCardEmotion(card_id, "judgebad")
            canuse = false
          end
          break
        end
      end
    end
    if canuse then
      use.card:addSubcard(card_id)
    else
      room:moveCardTo(card_id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, guhuo.name)
      room:invalidateSkill(player, guhuo.name, "-turn")
      if not player.dead and Fk:getCardById(use.card.fake_subcards[1]).color == Card.Red then
        player:drawCards(1, guhuo.name)
      end
      return ""
    end
  end,
  enabled_at_play = function(self, player)
    return not player:isKongcheng()
  end,
  enabled_at_response = function(self, player, response)
    return not player:isKongcheng()
  end,
})

return guhuo
