
local anjiz = fk.CreateSkill{
  name = "anjiz",
}

Fk:loadTranslationTable{
  ["anjiz"] = "黯击",
  [":anjiz"] = "你可以弃置X张黑色牌，视为使用或打出一张无次数限制的【杀】或【闪】，若此【杀】造成伤害，"..
  "你可以令至多X名角色各摸一张牌（X为本阶段你使用此技能的次数）。",

  ["#anjiz"] = "黯击：弃置%arg张黑色牌，视为使用或打出【杀】或【闪】",
  ["#anjiz-choose"] = "黯击：你可以令至多%arg名角色各摸一张牌",

  ["$anjiz1"] = "黄泉蚀尽七情，唯余一腔杀念！",
  ["$anjiz2"] = "三界无公道，四海我独行！",
}

anjiz:addEffect("viewas", {
  pattern = "slash,jink",
  prompt = function (self, player)
    return "#anjiz:::"..(player:usedSkillTimes(anjiz.name, Player.HistoryPhase) + 1)
  end,
  filter_pattern = function (self, player, card_name, selected)
    local n = player:usedSkillTimes(anjiz.name, Player.HistoryPhase) + 1
    return {
      min_num = n,
      max_num = n,
      pattern = "",
      subcards = {}
    }
  end,
  interaction_helper = function(self, player)
    local all_names = { "slash", "jink" }
    local names = player:getViewAsCardNames(anjiz.name, all_names)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected < player:usedSkillTimes(anjiz.name, Player.HistoryPhase) + 1 and
      Fk:getCardById(to_select).color == Card.Black and not player:prohibitDiscard(to_select)
  end,
  view_as = function(self, player, cards)
    if self.interaction.data == nil or #cards ~= player:usedSkillTimes(anjiz.name, Player.HistoryPhase) + 1 then return end
    local card = Fk:cloneCard(self.interaction.data, nil, nil, anjiz.name)
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    player.room:throwCard(use.card.fake_subcards, anjiz.name, player, player)
    use.extraUse = true
  end,
  after_use = function (self, player, use)
    if not player.dead and use.card.trueName == "slash" and use.damageDealt then
      local room = player.room
      local n = player:usedSkillTimes(anjiz.name, Player.HistoryPhase)
      local tos = room:askToChoosePlayers(player, {
        targets = room:getAlivePlayers(false),
        min_num = 1,
        max_num = n,
        skill_name = anjiz.name,
        cancelable = true,
        prompt = "#anjiz-choose:::"..n,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        for _, p in ipairs(tos) do
          if not p.dead then
            p:drawCards(1, anjiz.name)
          end
        end
      end
    end
  end,
  enabled_at_play = function(self, player)
    return #player:getCardIds("he") > player:usedSkillTimes(anjiz.name, Player.HistoryPhase)
  end,
  enabled_at_response = function(self, player, response)
    return #player:getCardIds("he") > player:usedSkillTimes(anjiz.name, Player.HistoryPhase)
  end,
})

anjiz:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, anjiz.name)
  end,
})

return anjiz
