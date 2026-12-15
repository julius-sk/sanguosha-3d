-- General: 杨彪 (tj333__yangbiao) / Skill: 昭汉 (tj333__zhaohan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhaohan.lua (FreeKill community package, GPL-3.0)
local zhaohan = fk.CreateSkill {
  name = "tj333__zhaohan",
}

Fk:loadTranslationTable{
  ["#tj333__zhaohan-start"] = "昭汉：你可以加1点体力上限并回复1点体力，然后随机一名其他角色视为对你使用一张【杀】",
  ["tj333__zhaohan"] = "昭汉",
  [":tj333__zhaohan"] = "准备阶段，你可以加1点体力上限并回复1点体力然后随机令一名其他角色视为对你使用一张【杀】。摸牌阶段，你可以多摸两张牌然后： 1.将两张手牌交给一名没有手牌的角色；2。弃置两张手牌。",

  ["#tj333__zhaohan-give"] = "昭汉：将两张手牌交给一名没有手牌的角色，或点“取消”则你弃置两张牌",

}

zhaohan:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
  end,
})

zhaohan:addEffect(fk.AfterDrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:usedSkillTimes(zhaohan.name, Player.HistoryPhase) > 0 and
      not player.dead and not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p:isKongcheng()
    end)
    if #targets > 0 and player:getHandcardNum() > 1 then
      local to, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 2,
        max_card_num = 2,
        min_num = 1,
        max_num = 1,
        targets = targets,
        pattern = ".|.|.|hand",
        skill_name = zhaohan.name,
        prompt = "#tj333__zhaohan-give",
        cancelable = true,
      })
      if #to > 0 and #cards > 0 then
        room:moveCardTo(cards, Player.Hand, to[1], fk.ReasonGive, zhaohan.name, nil, false, player)
        return
      end
    end
    room:askToDiscard(player, {
      min_num = 2,
      max_num = 2,
      include_equip = false,
      skill_name = zhaohan.name,
      cancelable = false,
    })
  end,
})

zhaohan:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

-- 准备阶段：可加1点体力上限并回复1点体力，然后随机一名其他角色视为对你使用一张【杀】（图鉴版新增）
zhaohan:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill("tj333__zhaohan") and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = "tj333__zhaohan", prompt = "#tj333__zhaohan-start" })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    if player:isWounded() then
      room:recover{ who = player, num = 1, recoverBy = player, skillName = "tj333__zhaohan" }
    end
    if player.dead then return end
    local slash = Fk:cloneCard("slash")
    slash.skillName = "tj333__zhaohan"
    local froms = table.filter(room:getOtherPlayers(player, false), function(p)
      return p:canUseTo(slash, player, { bypass_distances = true, bypass_times = true })
    end)
    if #froms > 0 then
      room:useVirtualCard("slash", nil, table.random(froms), player, "tj333__zhaohan", true)
    end
  end,
})

return zhaohan
