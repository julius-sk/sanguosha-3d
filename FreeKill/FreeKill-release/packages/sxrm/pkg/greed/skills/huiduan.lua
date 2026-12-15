local huiduan = fk.CreateSkill {
  name = "huiduan",
}

Fk:loadTranslationTable{
  ["huiduan"] = "挥断",
  [":huiduan"] = "其他角色出牌阶段开始时，你可以交给其一张牌令其<a href='zhengsu_desc'>整肃</a>；"..
  "其选择整肃奖励时，其可以背水：减1点体力上限且你获得相同奖励，此技能本轮失效。",

  ["#huiduan-invoke"] = "挥断：你可交给 %dest 一张牌令其整肃",
  ["#huiduan-beishui"] = "挥断：你可以减1点体力上限，令你和 %dest 获得所有整肃奖励",
  ["#huiduan-choice"] = "挥断：选择你本回合“整肃”的条件",
  ["#huiduan-reward"] = "挥断：“整肃”成功，选择一项整肃奖励",
}

local U = require "packages.utility.utility"

huiduan:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huiduan.name) and target ~= player and not player:isNude()
      and target.phase == Player.Play and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      skill_name = huiduan.name, include_equip = true, max_num = 1, min_num = 1,
      prompt = "#huiduan-invoke::"..target.id,
    })
    if #cards == 1 then
      event:setCostData(self, { tos = {target}, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:obtainCard(target, event:getCostData(self).cards, false, fk.ReasonGive, player, huiduan.name)
    if target.dead then return end
    U.startZhengsu(player, target, huiduan.name, "#huiduan-choice::"..target.id)
  end,
})

huiduan:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Discard and not target.dead and not player.dead
      and U.checkZhengsu(player, target, huiduan.name)
  end,
  on_use = function(self, event, target, player, data)
    local choices = {"draw2"}
    if target:isWounded() then
      table.insert(choices, 1, "recover")
    end
    U.askToZhengsuReward(target, {
      from = player, choices = choices, prompt = "#huiduan-reward", skill_name = huiduan.name,
    })
  end,
})

huiduan:addEffect(U.ZhengsuRewarding, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not target.dead and not player.dead and
      data.player == player and data.skill_name == huiduan.name
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(target, {
      skill_name = huiduan.name,
      prompt = "#huiduan-beishui::"..player.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = {"draw2", "recover"}
    local rewards = table.connect(choices, U.getZhengsuExtraRewards(room))
    data.rewards = rewards
    data.extra_data = data.extra_data or {}
    data.extra_data.huiduan_beishui = true
    room:invalidateSkill(data.from, huiduan.name, "-round")
    room:changeMaxHp(player, -1)
  end,
})

huiduan:addEffect(U.ZhengsuRewarded, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and
      data.from == player
      and data.extra_data and data.extra_data.huiduan_beishui
  end,
  on_use = function(self, event, target, player, data)
    for _, r in ipairs(data.rewards) do
      U.rewardZhengsu(player, player, r, huiduan.name)
    end
  end,
})

return huiduan
