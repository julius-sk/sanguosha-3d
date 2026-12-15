
local suoxue = fk.CreateSkill {
  name = "ofl_qg__suoxue",
}

Fk:loadTranslationTable {
  ["ofl_qg__suoxue"] = "索穴",
  [":ofl_qg__suoxue"] = "你使用【杀】指定唯一目标后，若其手牌数大于你，你可以将手牌摸至与该角色相同；"..
  "若其手牌数小于你，你可以弃置一张手牌令此【杀】不可被响应。",

  ["#ofl_qg__suoxue-draw"] = "索穴：你可以将手牌摸至%arg张",
  ["#ofl_qg__suoxue-discard"] = "索穴：你可以弃置一张手牌，令此【杀】不可被响应",
}

suoxue:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(suoxue.name) and
      data.card.trueName == "slash" and data:isOnlyTarget(data.to) and
      player:getHandcardNum() ~= data.to:getHandcardNum()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player:getHandcardNum() < data.to:getHandcardNum() then
      return room:askToSkillInvoke(player, {
        skill_name = suoxue.name,
        prompt = "#ofl_qg__suoxue-draw:::"..data.to:getHandcardNum(),
      })
    elseif player:getHandcardNum() > data.to:getHandcardNum() then
      local card = room:askToDiscard(player, {
        skill_name = suoxue.name,
        min_num = 1,
        max_num = 1,
        include_equip = false,
        prompt = "#ofl_qg__suoxue-discard",
        cancelable = true,
        skip = true,
      })
      if #card > 0 then
        event:setCostData(self, { cards = card })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getHandcardNum() < data.to:getHandcardNum() then
      player:drawCards(data.to:getHandcardNum() - player:getHandcardNum(), suoxue.name)
    else
      room:throwCard(event:getCostData(self).cards, suoxue.name, player, player)
      data.use:setDisresponsive()
    end
  end,
})

return suoxue
