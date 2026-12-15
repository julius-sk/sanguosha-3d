-- 庞宏 (tj177__panghong) / 评骘 (tj177__pingzhi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/pingzhi.lua (FreeKill community package, GPL-3.0)

local tj177__pingzhi = fk.CreateSkill {
  name = "tj177__pingzhi",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj177__pingzhi"] = "评骘",
  [":tj177__pingzhi"] = "转换技，出牌阶段限一次，你可以观看一名角色手牌并选择其中一张牌展示，①你弃置此牌，其视为对你使用一张【火攻】，若未造成伤害则此技能视为未使用过；②其使用此牌，若造成伤害则此技能视为未使用过。",

  ["#tj177__pingzhi-yang"] = "评骘：观看并选择一名角色一张手牌，你弃置之，其视为对你使用【火攻】",
  ["#tj177__pingzhi-yin"] = "评骘：观看并选择一名角色一张手牌，其使用之",
  ["#tj177__pingzhi_show-yang"] = "评骘：弃置 %dest 的一张手牌，其视为对你使用【火攻】",
  ["#tj177__pingzhi_show-yin"] = "评骘：选择 %dest 的一张手牌，其使用之",
  ["#tj177__pingzhi-use"] = "评骘：请使用这张牌",

}

tj177__pingzhi:addEffect("active", {
  anim_type = "switch",
  prompt = function (self, player, selected_cards, selected_targets)
    return "#tj177__pingzhi-"..player:getSwitchSkillState(tj177__pingzhi.name, false, true)
  end,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj177__pingzhi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card
    local prompt = "#tj177__pingzhi_show-"..player:getSwitchSkillState(tj177__pingzhi.name, true, true).."::"..target.id
    if target == player then
      if player:getSwitchSkillState(tj177__pingzhi.name, true) == fk.SwitchYang then
        card = room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = tj177__pingzhi.name,
          cancelable = false,
          pattern = nil,
          prompt = prompt,
          skip = true,
        })
        if #card == 0 then return end
        card = card[1]
      else
        card = room:askToCards(player, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = tj177__pingzhi.name,
          cancelable = false,
          prompt = prompt,
        })
        card = card[1]
      end
    else
      card = room:askToChooseCard(player, {
        target = target,
        flag = { card_data = {{ target.general, target:getCardIds("h") }} },
        skill_name = tj177__pingzhi.name,
        prompt = prompt,
      })
    end
    target:showCards(card)
    if player:getSwitchSkillState(tj177__pingzhi.name, true) == fk.SwitchYang then
      if not player:prohibitDiscard(card) then
        room:throwCard(card, tj177__pingzhi.name, target, player)
        if not player.dead and not target.dead and target:canUseTo(Fk:cloneCard("fire_attack"), player) then
          local use = room:useVirtualCard("fire_attack", nil, target, player, tj177__pingzhi.name)
          if not (use and use.damageDealt) then
            player:setSkillUseHistory(tj177__pingzhi.name, 0, Player.HistoryPhase)
          end
        end
      end
    else
      card = Fk:getCardById(card)
      if #card:getDefaultTarget(target, {bypass_times = true}) > 0 then
        local use = room:askToUseRealCard(target, {
          pattern = {card.id},
          skill_name = tj177__pingzhi.name,
          prompt = "#tj177__pingzhi-use",
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
          cancelable = false,
        })
        if use and use.damageDealt then
          player:setSkillUseHistory(tj177__pingzhi.name, 0, Player.HistoryPhase)
        end
      end
    end
  end,
})

-- AI：阳（弃其一张牌，其对你用火攻）选手牌最多的敌人，体力 ≤1 时不用；
-- 阴（其使用被选中的牌）选手牌最多的其他友方。选牌是 askToChooseCard，没有策略（随机）。
tj177__pingzhi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local yang = player:getSwitchSkillState(self.skill_name, false) == fk.SwitchYang
    if yang and player.hp <= 1 then return nil end
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local ok = p ~= player and (yang and ai:isEnemy(p) or (not yang and ai:isFriend(p)))
      if ok and p:getHandcardNum() > n then best, n = p, p:getHandcardNum() end
    end
    if not best then return nil end
    return { {}, { best } }, yang and 60 or 40
  end,
})

return tj177__pingzhi
