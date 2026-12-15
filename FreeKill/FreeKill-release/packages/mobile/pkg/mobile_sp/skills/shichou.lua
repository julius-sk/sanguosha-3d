
local shichou = fk.CreateSkill{
  name = "mobile__shichou",
}

Fk:loadTranslationTable{
  ["mobile__shichou"] = "誓仇",
  [":mobile__shichou"] = "你使用【杀】可以多选择X名角色为目标（X为你已损失的体力值）。你使用【杀】结算后，若造成了至少X点伤害，你摸一张牌。",

  ["#mobile__shichou-choose"] = "誓仇：你可以为此%arg额外指定至多%arg2个目标",

  ["$mobile__shichou1"] = "此仇不报，还有何面目立于世间？！",
  ["$mobile__shichou2"] = "誓要让手中银枪饱饮鲜血！",
}

shichou:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shichou.name) and
      data.card.trueName == "slash" and player:isWounded() and #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = player:getLostHp(),
      targets = data:getExtraTargets(),
      skill_name = shichou.name,
      prompt = "#mobile__shichou-choose:::"..data.card:toLogString()..":"..player:getLostHp(),
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos)
  end,
})

shichou:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(shichou.name) and
      data.card.trueName == "slash" and data.damageDealt and player:isWounded() then
      local n = 0
      player.room.logic:getCurrentEvent():searchEvents(GameEvent.Damage, 1, function (e)
        if not e.data.prevented and e.data.card and e.data.card == data.card then
          n = n + e.data.damage
        end
      end)
      return n >= player:getLostHp()
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:drawCards(player:getLostHp(), shichou.name)
  end,
})

return shichou
