local miaoji = fk.CreateSkill {
  name = "miaoji",
}

Fk:loadTranslationTable{
  ["miaoji"] = "妙计",
  [":miaoji"] = "每回合限一次，你可以消耗1~3点谋略值，视为使用对应的牌：1.【过河拆桥】；3.【无懈可击】或【无中生有】。",

  ["#miaoji"] = "妙计：消耗%arg2点谋略值，视为使用【%arg】",

  ["$miaoji1"] = "计能规于未肇，虑能防于未然。",
  ["$miaoji2"] = "心静则神策生，虑远则计谋成。",
}

local U = require "packages.mini.mini_util"

miaoji:addEffect("viewas", {
  pattern = "dismantlement,nullification,ex_nihilo",
  prompt = function (self, player)
    local all_names = {
      ["dismantlement"] = 1,
      ["nullification"] = 3,
      ["ex_nihilo"] = 3,
    }
    local n = math.max(all_names[self.interaction.data] - player:getMark("@mini_moulue_discount"), 0)
    return "#miaoji:::" .. self.interaction.data .. ":" .. n
  end,
  interaction = function(self, player)
    local names = {}
    if player:getMark("@mini_moulue") + player:getMark("@mini_moulue_discount") > 2 then
      names = { "dismantlement", "nullification", "ex_nihilo" }
    elseif player:getMark("@mini_moulue") + player:getMark("@mini_moulue_discount") > 0 then
      names = { "dismantlement" }
    end
    names = player:getViewAsCardNames(miaoji.name, names)
    return UI.CardNameBox { choices = names, all_choices = { "dismantlement", "nullification", "ex_nihilo" } }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if not self.interaction.data then return nil end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = miaoji.name
    return card
  end,
  before_use = function(self, player, use)
    local names = {
      ["dismantlement"] = 1,
      ["nullification"] = 3,
      ["ex_nihilo"] = 3,
    }
    local n = math.max(names[self.interaction.data] - player:getMark("@mini_moulue_discount"), 0)
    player.room:setPlayerMark(player, "@mini_moulue_discount", 0)
    U.handleMoulue(player, -n)
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(miaoji.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    if response or player:usedSkillTimes(miaoji.name, Player.HistoryTurn) > 0 then return end
    local names = {}
    if player:getMark("@mini_moulue") + player:getMark("@mini_moulue_discount") > 2 then
      names = { "dismantlement", "nullification", "ex_nihilo" }
    elseif player:getMark("@mini_moulue") + player:getMark("@mini_moulue_discount") > 0 then
      names = { "dismantlement" }
    end
    return #player:getViewAsCardNames(miaoji.name, names) > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return player:usedSkillTimes(miaoji.name, Player.HistoryTurn) == 0 and
      player:getMark("@mini_moulue") + player:getMark("@mini_moulue_discount") > 2
  end,
})

miaoji:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@mini_moulue", 0)
  player.room:setPlayerMark(player, "@mini_moulue_discount", 0)
end)

miaoji:addAI(nil, "vs_skill")

return miaoji
