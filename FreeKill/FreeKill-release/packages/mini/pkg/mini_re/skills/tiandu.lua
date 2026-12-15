local tiandu = fk.CreateSkill({
  name = "mini_mou__tiandu",
  tags = { Skill.Switch },
})

Fk:loadTranslationTable{
  ["mini_mou__tiandu"] = "天妒",
  [":mini_mou__tiandu"] = "转换技，出牌阶段开始时，阳：你可以弃置两张牌，然后视为使用一张普通锦囊牌；"..
  "阴：你进行判定并于判定牌生效后获得此判定牌：若结果与你本局游戏发动〖天妒〗弃置过的牌花色相同，你受到1点无来源伤害。",

  [":mini_mou__tiandu_yang"] = "转换技，出牌阶段开始时，"..
  "<font color=\"#E0DB2F\">阳：你可以弃置两张牌，然后视为使用一张普通锦囊牌；</font>"..
  "<font color=\"gray\">阴：你进行判定并于判定牌生效后获得此判定牌：若结果与你本局游戏发动〖天妒〗弃置过的牌花色相同，你受到1点无来源伤害。</font>",
  [":mini_mou__tiandu_yin"] = "转换技，出牌阶段开始时，"..
  "<font color=\"gray\">阳：你可以弃置两张牌，然后视为使用一张普通锦囊牌；</font>"..
  "<font color=\"#E0DB2F\">阴：你进行判定并于判定牌生效后获得此判定牌：若结果与你本局游戏发动〖天妒〗弃置过的牌花色相同，你受到1点无来源伤害。</font>",

  ["#mini_mou__tiandu-invoke"] = "天妒：你可以弃置两张牌，视为使用普通锦囊牌",
  ["#mini_mou__tiandu-use"] = "天妒：视为使用普通锦囊牌",
  ["@[suits]mini_mou__tiandu"] = "天妒",

  ["$mini_mou__tiandu1"] = "顺应天命，即为大道所归。",
  ["$mini_mou__tiandu2"] = "计高于人，为天所妒。",
}

local U = require "packages.utility.utility"

tiandu:addEffect(fk.EventPhaseStart, {
  anim_type = "switch",
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(tiandu.name) and
      player == target and
      player.phase == Player.Play and
      (player:getSwitchSkillState(tiandu.name, false) == fk.SwitchYin or player:getHandcardNum() > 1)
  end,
  on_cost = function(self, event, target, player, data)
    ---@type string
    local skillName = tiandu.name
    if player:getSwitchSkillState(skillName, false) == fk.SwitchYang then
      local cards = player.room:askToDiscard(
        player,
        {
          min_num = 2,
          max_num = 2,
          include_equip = true,
          skill_name = skillName,
          cancelable = true,
          pattern = ".",
          prompt = "#mini_mou__tiandu-invoke",
          skip = true
        }
      )
      if #cards > 0 then
        event:setCostData(self, cards) 
        return true
      end
    else
      event:setCostData(self, {})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tiandu.name
    local room = player.room
    local cards = event:getCostData(self)
    if #cards > 0 then
      room:notifySkillInvoked(player, skillName)
      player:broadcastSkillInvoke(skillName, 1)
      local suits = player:getTableMark("@[suits]mini_mou__tiandu")
      local updata_mark = false
      for _, id in ipairs(cards) do
        local suit = Fk:getCardById(id).suit
        if suit ~= Card.NoSuit and table.insertIfNeed(suits, suit) then
          updata_mark = true
        end
      end
      if updata_mark then
        room:setPlayerMark(player, "@[suits]mini_mou__tiandu", suits)
      end
      room:throwCard(cards, skillName, player, player)
      if player.dead then return end
      room:askToUseVirtualCard(player, {
        name = Fk:getAllCardNames("t"),
        skill_name = tiandu.name,
        prompt = "#mini_mou__tiandu-use",
        cancelable = true,
      })
    else
      room:notifySkillInvoked(player, skillName)
      player:broadcastSkillInvoke(skillName, 2)
      local suits = player:getTableMark("@[suits]mini_mou__tiandu")
      local judge_pattern = table.concat(table.map(suits, function (suit)
        return U.ConvertSuit(suit, "int", "str")
      end), ",")
      local judge = {
        who = player,
        reason = skillName,
        pattern = ".|.|".. judge_pattern,
      }
      room:judge(judge)
      if table.contains(suits, judge.card.suit) and not player.dead then
        room:damage{
          to = player,
          damage = 1,
          skillName = skillName,
        }
      end
    end
  end,
})

tiandu:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == tiandu.name and player.room:getCardArea(data.card.id) == Card.Processing
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player.id, data.card, true)
  end,
})

tiandu:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@[suits]mini_mou__tiandu", 0)
end)

return tiandu
