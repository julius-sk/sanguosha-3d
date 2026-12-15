
local beirong = fk.CreateSkill {
  name = "beirong",
}

Fk:loadTranslationTable{
  ["beirong"] = "备戎",
  [":beirong"] = "每回合限一次，你可以将手牌数调整至当前体力值或体力上限，视为使用一张基本牌，"..
  "然后你本回合下次使用基本牌时，将手牌数调整至未选择的一项，且若此牌与你之前使用的牌牌名相同，此牌数值+1。",

  ["#beirong"] = "备戎：将手牌数调整至当前体力值或体力上限，视为使用基本牌（先选择使用的牌名和目标）",
  ["#beirong-choice"] = "备戎：将手牌调整至体力值或体力上限",

  ["$beirong1"] = "",
  ["$beirong2"] = "",
}

beirong:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#beirong",
  interaction_helper = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(beirong.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_names = all_names }
  end,
  card_filter = Util.FalseFunc,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {},
  },
  view_as = function(self, player, cards)
    if self.interaction.data == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = beirong.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "Hp", "MaxHp" },
      skill_name = beirong.name,
      prompt = "#beirong-choice",
    })
    room:setPlayerMark(player, "beirong-turn", { use.card, choice })
    local n = player:getHandcardNum() - player.hp
    if choice == "MaxHp" then
      n = player:getHandcardNum() - player.maxHp
    end
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = beirong.name,
        cancelable = false,
      })
    elseif n < 0 then
      player:drawCards(-n, beirong.name)
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(beirong.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(beirong.name, Player.HistoryTurn) == 0
  end,
})

beirong:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(beirong.name) and
      data.card.type == Card.TypeBasic and player:getMark("beirong-turn") ~= 0 and
      data.card ~= player:getTableMark("beirong-turn")[1]
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local dat = player:getTableMark("beirong-turn")
    room:setPlayerMark(player, "beirong-turn", 0)
    if dat[1].trueName == data.card.trueName then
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
    end
    local n = player:getHandcardNum() - player.hp
    if dat[2] == "Hp" then
      n = player:getHandcardNum() - player.maxHp
    end
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = beirong.name,
        cancelable = false,
      })
    elseif n < 0 then
      player:drawCards(-n, beirong.name)
    end
  end,
})

return beirong
