-- General: 杨修 (tj036__yangxiu)
-- Skill: 鸡肋 (tj036__jilei)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jilei.lua

local jilei = fk.CreateSkill {
  name = "tj036__jilei",
}

Fk:loadTranslationTable{
  ["tj036__jilei"] = "鸡肋",
  [":tj036__jilei"] = "当你受到伤害后，你可以声明一种牌的类别，令伤害来源不能使用、打出或弃置你声明的此类手牌直到其下回合开始。",

  ["#tj036__jilei-invoke"] = "鸡肋：声明一种类别，%dest 不能使用、打出、弃置该类别的手牌直到其下回合开始",
  ["@tj036__jilei"] = "鸡肋",

}

jilei:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jilei.name) and data.from and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = {"basic", "trick", "equip", "Cancel"},
      skill_name = jilei.name,
      prompt = "#tj036__jilei-invoke::"..data.from.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {tos = {data.from}, choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:addTableMarkIfNeed(data.from, "@tj036__jilei", choice.."_char")
  end,
})

jilei:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@tj036__jilei") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj036__jilei", 0)
  end,
})

jilei:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if table.contains(player:getTableMark("@tj036__jilei"), card:getTypeString() .. "_char") then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_response = function(self, player, card)
    if table.contains(player:getTableMark("@tj036__jilei"), card:getTypeString() .. "_char") then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_discard = function(self, player, card)
    return table.contains(player:getTableMark("@tj036__jilei"), card:getTypeString() .. "_char")
  end,
})

-- AI：伤害来源是敌人时声明基本牌（封杀/闪/桃），队友不发动
jilei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[6] or ""):split(":"))[3] or "")
    local from = id and ai.room:getPlayerById(id)
    if from and ai:isEnemy(from) then return { "basic" }, 1 end
    return { "Cancel" }, 0
  end,
})

return jilei
