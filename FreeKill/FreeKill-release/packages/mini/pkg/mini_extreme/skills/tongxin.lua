local tongxin = fk.CreateSkill {
  name = "mini__tongxin",
  tags = { Skill.Rhyme },
}

Fk:loadTranslationTable{
  ["mini__tongxin"] = "同心",
  [":mini__tongxin"] = "<a href='RhymeSkill'>韵律技</a>，出牌阶段限一次，平：你可以令一名其他角色交给你一张手牌，然后若其手牌数不大于你，" ..
  "其摸一张牌；仄：你可以交给一名其他角色一张手牌，然后若其手牌数不小于你，你对其造成1点伤害。<br>转韵：出牌阶段，使用本回合未使用过的类型的牌。",

  [":mini__tongxin_yang"] = "<a href='RhymeSkill'>韵律技</a>，出牌阶段限一次，<font color=\"#E0DB2F\">"..
  "平：你可以令一名其他角色交给你一张手牌，然后若其手牌数不大于你，其摸一张牌；</font>"..
  "仄：你可以交给一名其他角色一张手牌，然后若其手牌数不小于你，你对其造成1点伤害。<br>"..
  "转韵：出牌阶段，使用本回合未使用过的类型的牌。",
  [":mini__tongxin_yin"] = "<a href='RhymeSkill'>韵律技</a>，出牌阶段限一次，"..
  "平：你可以令一名其他角色交给你一张手牌，然后若其手牌数不大于你，其摸一张牌；"..
  "<font color=\"#E0DB2F\">仄：你可以交给一名其他角色一张手牌，然后若其手牌数不小于你，你对其造成1点伤害。</font><br>"..
  "转韵：出牌阶段，使用本回合未使用过的类型的牌。",

  ["#mini__tongxin-level"] = "同心：令一名角色交给你一张手牌，然后若其手牌数不大于你，其摸一张牌",
  ["#mini__tongxin-oblique"] = "同心：交给一名其他角色一张手牌，然后若其手牌数不小于你，你对其造成1点伤害",
  ["#mini__tongxin-give"] = "同心：你需交给 %src 一张手牌",
  ["@mini__tongxin-turn"] = "同心",

  ["$mini__tongxin1"] = "嘘~心悦何须盟誓，二人同心足矣。",
  ["$mini__tongxin2"] = "看！公瑾与我，如钱之两面，此方口自然为心！",
}

local miniUtil = require "packages.mini.mini_util"

tongxin:addEffect("active", {
  anim_type = "control",
  card_num = function(self, player)
    if player:getSwitchSkillState(tongxin.name, false) == fk.SwitchYang then
      return 0
    else
      return 1
    end
  end,
  target_num = 1,
  prompt = function(self, player)
    if player:getSwitchSkillState(tongxin.name, false) == fk.SwitchYang then
      return "#mini__tongxin-level"
    else
      return "#mini__tongxin-oblique"
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tongxin.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    if player:getSwitchSkillState(tongxin.name, false) == fk.SwitchYang then
      return false
    else
      return #selected == 0 and Fk:currentRoom():getCardArea(to_select) ~= Player.Equip
    end
  end,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 and to_select ~= player then
      if player:getSwitchSkillState(tongxin.name, false) == fk.SwitchYang then
        return not to_select:isKongcheng()
      else
        return true
      end
    end
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = tongxin.name
    local player = effect.from
    local target = effect.tos[1]
    if player:getSwitchSkillState(skillName, false) == fk.SwitchYang then
      local card = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        skill_name = skillName,
        prompt = "#mini__tongxin-give:" .. player.id,
        cancelable = false,
      })
      room:obtainCard(player, card, false, fk.ReasonGive, target, skillName)
      if target:isAlive() and target:getHandcardNum() <= player:getHandcardNum() then
        target:drawCards(1, skillName)
      end
    else
      room:obtainCard(target, effect.cards[1], false, fk.ReasonGive, player, skillName)
      if target:isAlive() and target:getHandcardNum() >= player:getHandcardNum() then
        room:damage{
          from = player,
          to = target,
          damage = 1,
          skillName = skillName,
        }
      end
    end
  end,
})

tongxin:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tongxin.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("mini__tongxin-turn")
    local t = data.card:getTypeString()
    if table.contains(mark, t) then return end
    if player.phase == Player.Play then
      miniUtil.changeRhyme(player, tongxin.name)
    end
    table.insert(mark, t)
    room:setPlayerMark(player, "mini__tongxin-turn", mark)
    -- 只在自己回合内显示，但是别人回合也能发，小心极荀彧
    if room:getCurrent() == player then
      room:setPlayerMark(player, "@mini__tongxin-turn", table.map(mark, function(e) return e.."_char" end ))
    end
  end,
})

return tongxin
