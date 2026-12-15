-- General: 魔华雄 (tj289__mohuaxiong)
-- Skill: 狂斧 (tj289__kuangfu) -- 耀武 (tj289__yaowu) 令受害者的非锁定技替换成的技能
-- 规则文字由用户于 2026-12-11 提供；实现改编自 tenyear/pkg/tenyear_huicui/skills/kuangfu.lua (GPL-3.0)
local kuangfu = fk.CreateSkill {
  name = "tj289__kuangfu",
}

Fk:loadTranslationTable{
  ["tj289__kuangfu"] = "狂斧",
  [":tj289__kuangfu"] = "出牌阶段限一次，你可以弃置场上一张装备牌，视为使用一张无距离与次数限制的【杀】。结算结束后："..
  "若弃置的不是你的牌且此【杀】未造成伤害，你弃置两张手牌；若弃置的是你的牌且此【杀】造成过伤害，你摸两张牌。",

  ["#tj289__kuangfu"] = "狂斧：弃置一名角色的一张装备，视为使用一张无距离次数限制的【杀】",
  ["#tj289__kuangfu-slash"] = "狂斧：视为使用一张【杀】",
}

kuangfu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj289__kuangfu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(kuangfu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and #to_select:getCardIds("e") > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "e",
      skill_name = kuangfu.name,
    })
    room:throwCard(id, kuangfu.name, target, player)
    if player.dead then return end
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = kuangfu.name,
      prompt = "#tj289__kuangfu-slash",
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      },
    })
    if not use or player.dead then return end
    if target == player and use.damageDealt then
      room:drawCards(player, 2, kuangfu.name)
    elseif target ~= player and not use.damageDealt then
      room:askToDiscard(player, {
        min_num = 2,
        max_num = 2,
        include_equip = false,
        skill_name = kuangfu.name,
        cancelable = false,
      })
    end
  end,
})

-- AI：拆装备最多的敌人的装备；随后的视为【杀】（askToUseVirtualCard 先找到这里）挑收益最高的目标；
-- 结算后的弃牌询问转交给弃牌询问自己的策略。
kuangfu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] ~= "virtual_viewas" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux then return aux:think(ai) end
        return nil
      end
      local card = Fk:cloneCard("slash")
      card.skillName = self.skill_name
      local best, best_val = nil, 0
      for _, p in ipairs(ai:getEnabledTargets()) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
      if best then return { {}, { best } }, best_val end
      return nil
    end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("e") > #best:getCardIds("e")) then best = p end
    end
    if best then return { {}, { best } }, 150 end
  end,
})

return kuangfu
