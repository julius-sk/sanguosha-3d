
local shouyue = fk.CreateSkill({
  name = "wzzz__shouyue",
  tags = { Skill.Lord },
})

Fk:loadTranslationTable{
  ["wzzz__shouyue"] = "授钺",
  [":wzzz__shouyue"] = "主公技，出牌阶段结束时，你可以令一名体力值不小于你的其他蜀势力角色选择一项："..
  "1.跳过下一个出牌阶段；2.视为对其攻击范围内你指定的一名角色使用一张【杀】。",

  ["#wzzz__shouyue-choose"] = "授钺：选择一名蜀势力角色，其选择视为对第二名角色使用【杀】或跳过下个出牌阶段",
  ["@@wzzz__shouyue_skip"] = "授钺",
  ["wzzz__shouyue_slash"] = "视为对 %dest 使用【杀】",
  ["wzzz__shouyue_skip"] = "跳过下一个出牌阶段",

  ["$wzzz__shouyue1"] = "匡扶汉室，岂能无诸将之助！",
  ["$wzzz__shouyue2"] = "大汉将士，何人敢战？",
}

shouyue:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shouyue.name) and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p.kingdom == "shu" and p.hp >= player.hp
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#wzzz__shouyue_active",
      prompt = "#wzzz__shouyue-choose",
      no_indicate = true,
    })
    if success and dat then
      event:setCostData(self, { extra_data = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from, to = event:getCostData(self).extra_data[1], event:getCostData(self).extra_data[2]
    room:doIndicate(player, { from })
    local choices = { "wzzz__shouyue_skip" }
    if not from:prohibitUse(Fk:cloneCard("slash")) and not from:isProhibited(to, Fk:cloneCard("slash")) then
      table.insert(choices, 1, "wzzz__shouyue_slash::" .. to.id)
    end
    if room:askToChoice(from, {
      choices = choices,
      skill_name = shouyue.name
    }) == "wzzz__shouyue_skip" then
      room:setPlayerMark(from, "@@wzzz__shouyue_skip", 1)
    else
      room:useVirtualCard("slash", nil, from, to, shouyue.name, true)
    end
  end,
})

shouyue:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@wzzz__shouyue_skip") > 0 and data.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@wzzz__shouyue_skip", 0)
    data.skipped = true
  end,
})

return shouyue
