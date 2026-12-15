
local sizi = fk.CreateSkill {
  name = "ofl_shi__sizi",
  tags = { Skill.Charge },
}

Fk:loadTranslationTable{
  ["ofl_shi__sizi"] = "肆恣",
  [":ofl_shi__sizi"] = "蓄力技（4/4），出牌阶段限一次，你可以减少任意点蓄力点，执行前等量项效果：" ..
  "1.你使用【杀】造成的伤害+1；2.你摸减少蓄力点数张牌；3.其他角色使用【杀】结算结束后，你可以视为对其使用一张【杀】；" ..
  "4.每回合结束时，若本回合没有角色使用过【杀】，你令一名角色失去1点体力。",

  ["#ofl_shi__sizi"] = "肆恣：消耗任意点蓄力点，执行前等量项效果",
  ["#ofl_shi__sizi-invoke"] = "肆恣：是否视为对 %dest 使用【杀】？",
  ["#ofl_shi__sizi-choose"] = "肆恣：令一名角色失去1点体力",

  ["$ofl_shi__sizi1"] = "公若假吾十万之兵，则不世之功可成也！",
  ["$ofl_shi__sizi2"] = "若使兵权遭缴，吾又将以何存？",
  ["$ofl_shi__sizi3"] = "匹夫妄自尊荣，今复能逞凶否？",
  ["$ofl_shi__sizi4"] = "我今纵横蜀中，还有谁可掣肘？",
  ["$ofl_shi__sizi5"] = "三军皆从我令，违者唯死一途！",
  ["$ofl_shi__sizi6"] = "复三分中原问鼎，数英雄唯我独尊！",
  ["$ofl_shi__sizi7"] = "已越蜀道天险，当乘青云直上！",
}

local U = require "packages.utility.utility"

sizi:addEffect("active", {
  anim_type = "offensive",
  audio_index = { 1, 2 },
  prompt = "#ofl_shi__sizi",
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    return UI.Spin {
      from = 1,
      to = player:getMark("skill_charge"),
    }
  end,
  can_use = function(self, player)
    return player:getMark("skill_charge") > 0 and player:usedSkillTimes(sizi.name) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local num = self.interaction.data
    U.skillCharged(player, -num)
    if player.dead then return end
    room:addPlayerMark(player, "ofl_shi__sizi_1", 1)
    if num >= 2 then
      player:drawCards(num, sizi.name)
      if player.dead then return end
      if num >= 3 then
        room:addPlayerMark(player, "ofl_shi__sizi_3", 1)
        if num >= 4 then
          room:addPlayerMark(player, "ofl_shi__sizi_4", 1)
        end
      end
    end
  end,
})

sizi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      data.card and data.card.trueName == "slash" and not data.chain and
      player:getMark("ofl_shi__sizi_1") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("ofl_shi__sizi_1"))
  end,
})

sizi:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and not target.dead and
      player:getMark("ofl_shi__sizi_3") > 0 and
      data.card and data.card.trueName == "slash" and
      player:canUseTo(Fk:cloneCard("slash", nil, nil, sizi.name), target, { bypass_distances = true, bypass_times = true })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = sizi.name,
      prompt = "#ofl_shi__sizi-invoke::"..target.id,
    }) then
      room:useVirtualCard("slash", nil, player, target, sizi.name, true)
    end
  end,
})

sizi:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("ofl_shi__sizi_4") > 0 and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.card.trueName == "slash"
      end, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      skill_name = sizi.name,
      prompt = "#ofl_shi__sizi-choose",
      cancelable = false,
    })[1]
    room:loseHp(to, 1, sizi.name, player)
  end,
})

sizi:addAcquireEffect(function (self, player)
  U.skillCharged(player, 4, 4)
end)

sizi:addLoseEffect(function (self, player)
  U.skillCharged(player, -4, -4)
end)

return sizi
