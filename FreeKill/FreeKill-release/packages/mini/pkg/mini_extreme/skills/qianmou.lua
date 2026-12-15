local qianmou = fk.CreateSkill {
  name = "mini__qianmou",
  related_skills = { "miaoji" },
}

Fk:loadTranslationTable{
  ["mini__qianmou"] = "谦谋",
  [":mini__qianmou"] = "游戏开始时，你可以弃置至多两张手牌，获得3倍数量的<a href='mini_moulue'>谋略值</a>；"..
  "当你的谋略值变化后，若与你的手牌数相同，你摸两张牌。",

  ["#mini__qianmou-invoke"] = "谦谋：你可弃置至多两张手牌并获得3倍数量的谋略值",

  ["$mini__qianmou1"] = "以吴为营，治平则生服也。",
  ["$mini__qianmou2"] = "谦尊而光，卑不可逾，君子之终也。",
}

---@type miniUtil
local miniUtil = require "packages.mini.mini_util"

qianmou:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qianmou.name) and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local ids = player.room:askToDiscard(
      player,
      {
        min_num = 1,
        max_num = 2,
        skill_name = qianmou.name,
        prompt = "#mini__qianmou-invoke",
        skip = true,
      }
    )

    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    ---@type integer[]
    local cards = event:getCostData(self).cards
    room:throwCard(cards, qianmou.name, player, player)

    miniUtil.handleMoulue(player, #cards * 3)
  end,
})

qianmou:addEffect(miniUtil.MolueChanged, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark(miniUtil.MoulueMark) == player:getHandcardNum()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, qianmou.name)
  end,
})

return qianmou
