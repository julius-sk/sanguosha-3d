
local zhengzhi = fk.CreateSkill {
  name = "mini__zhengzhi",
}

Fk:loadTranslationTable{
  ["mini__zhengzhi"] = "政治",
  [":mini__zhengzhi"] = "每回合限一次，其他角色使用与“舆图”不同颜色的牌指定你为目标时，你可以令其弃置一张与此牌类别相同的牌，"..
  "否则此牌对你无效。然后你摸一张牌。",

  ["#mini__zhengzhi-invoke"] = "政治：%dest 对你使用%arg，你可以令其选择弃牌或此牌对你无效，你摸一张牌",
  ["#mini__zhengzhi-discard"] = "政治：你须弃置一张%arg牌，否则此牌对 %src 无效",
}

zhengzhi:addEffect(fk.TargetSpecifying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(zhengzhi.name) and
      data.to == player and not target.dead and
      player:getMark("@mini__dili-turn") ~= 0 and data.card:getColorString() ~= player:getMark("@mini__dili-turn") and
      player:usedSkillTimes(zhengzhi.name, Player.HistoryTurn) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhengzhi.name,
      prompt = "#mini__zhengzhi-invoke::"..target.id..":"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #room:askToDiscard(target, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = zhengzhi.name,
      cancelable = true,
      pattern = ".|.|.|.|.|"..data.card:getTypeString(),
      prompt = "#mini__zhengzhi-discard:"..player.id,
    }) == 0 then
      data:setNullified(player)
    end
    if not player.dead then
      player:drawCards(1, zhengzhi.name)
    end
  end,
})

return zhengzhi
