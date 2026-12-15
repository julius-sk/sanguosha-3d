-- 谋丁奉 (tj207__moudingfeng) / 奋迅 (tj207__fenxun)
-- original

local tj207__fenxun = fk.CreateSkill {
  name = "tj207__fenxun",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj207__fenxun"] = "奋迅",
  [":tj207__fenxun"] = "限定技，出牌阶段，你可以按任意顺序执行下列任意选项：1.移动场上一张装备牌；2。将你的手牌数调整至体力上限；3.你本回合计算与其他角色的距离-1；4.将你的一张牌当【火攻】使用。你每少执行一项你获得一个阴阳鱼，当你累计造成或受到四点属性伤害后，此技能视为未使用过。",

  ["#tj207__fenxun"] = "奋迅：按任意顺序执行任意项，每少执行一项获得一个阴阳鱼",
  ["#tj207__fenxun-choice"] = "奋迅：选择要执行的一项，或点“结束”",
  ["tj207__fenxun_move"] = "移动场上一张装备牌",
  ["tj207__fenxun_hand"] = "将手牌数调整至体力上限",
  ["tj207__fenxun_distance"] = "本回合计算与其他角色的距离-1",
  ["tj207__fenxun_fire"] = "将一张牌当【火攻】使用",
  ["tj207__fenxun_finish"] = "结束",
  ["#tj207__fenxun-move"] = "奋迅：选择两名角色，移动场上一张装备牌",
  ["#tj207__fenxun-fire"] = "奋迅：将一张牌当【火攻】使用",
  ["@tj207__fenxun_damage"] = "奋迅",
}

tj207__fenxun:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj207__fenxun",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(tj207__fenxun.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, "@tj207__fenxun_damage", 0)
    local all_choices = { "tj207__fenxun_move", "tj207__fenxun_hand", "tj207__fenxun_distance",
      "tj207__fenxun_fire", "tj207__fenxun_finish" }
    local done, skipped = {}, {}
    while not player.dead do
      local choices = {}
      if not done.tj207__fenxun_move and not skipped.tj207__fenxun_move and
        #room:canMoveCardInBoard("e") > 0 then
        table.insert(choices, "tj207__fenxun_move")
      end
      if not done.tj207__fenxun_hand and player:getHandcardNum() ~= player.maxHp then
        table.insert(choices, "tj207__fenxun_hand")
      end
      if not done.tj207__fenxun_distance then
        table.insert(choices, "tj207__fenxun_distance")
      end
      if not done.tj207__fenxun_fire and not skipped.tj207__fenxun_fire and not player:isNude() then
        table.insert(choices, "tj207__fenxun_fire")
      end
      if #choices == 0 then break end
      table.insert(choices, "tj207__fenxun_finish")
      local choice = room:askToChoice(player, {
        choices = choices,
        all_choices = all_choices,
        skill_name = tj207__fenxun.name,
        prompt = "#tj207__fenxun-choice",
      })
      if choice == "tj207__fenxun_move" then
        local tos = room:askToChooseToMoveCardInBoard(player, {
          skill_name = tj207__fenxun.name,
          prompt = "#tj207__fenxun-move",
          flag = "e",
          cancelable = true,
        })
        if #tos == 2 and room:askToMoveCardInBoard(player, {
          target_one = tos[1],
          target_two = tos[2],
          skill_name = tj207__fenxun.name,
          flag = "e",
        }) then
          done[choice] = true
        else
          skipped[choice] = true
        end
      elseif choice == "tj207__fenxun_hand" then
        local x = player:getHandcardNum() - player.maxHp
        if x < 0 then
          player:drawCards(-x, tj207__fenxun.name)
        elseif x > 0 then
          room:askToDiscard(player, {
            min_num = x,
            max_num = x,
            include_equip = false,
            skill_name = tj207__fenxun.name,
            cancelable = false,
          })
        end
        done[choice] = true
      elseif choice == "tj207__fenxun_distance" then
        room:addPlayerMark(player, "tj207__fenxun_distance-turn", 1)
        done[choice] = true
      elseif choice == "tj207__fenxun_fire" then
        local use = room:askToUseVirtualCard(player, {
          name = "fire_attack",
          skill_name = tj207__fenxun.name,
          prompt = "#tj207__fenxun-fire",
          cancelable = true,
          card_filter = { n = 1 },
        })
        if use then
          done[choice] = true
        else
          skipped[choice] = true
        end
      else
        break
      end
    end
    if player.dead then return end
    local n = 4
    for _, _ in pairs(done) do
      n = n - 1
    end
    if n > 0 then
      -- one yin-yang fish per option not executed (the mark is functional when the hegemony package is installed)
      room:addPlayerMark(player, "@tj02__yinyangfish", n)
      if Fk.skills["tj02__yinyangfish&"] and not player:hasSkill("tj02__yinyangfish&", true) then
        room:handleAddLoseSkills(player, "tj02__yinyangfish&", nil, false, true)
      end
    end
  end,
})

tj207__fenxun:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("tj207__fenxun_distance-turn")
  end,
})

-- after dealing or taking 4 points of natured damage in total (counted since the last use), reset the skill
local spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj207__fenxun.name, true) and
      data.damageType ~= fk.NormalDamage and
      player:usedSkillTimes(tj207__fenxun.name, Player.HistoryGame) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@tj207__fenxun_damage") + data.damage
    if n >= 4 then
      room:setPlayerMark(player, "@tj207__fenxun_damage", 0)
      player:setSkillUseHistory(tj207__fenxun.name, 0, Player.HistoryGame)
    else
      room:setPlayerMark(player, "@tj207__fenxun_damage", n)
    end
  end,
}
tj207__fenxun:addEffect(fk.Damage, spec)
tj207__fenxun:addEffect(fk.Damaged, spec)

local function fireTarget(ai)
  return table.find(ai.room:getOtherPlayers(ai.player, false), function(p)
    return ai:isEnemy(p) and not p:isKongcheng()
  end)
end

-- AI：出牌阶段末尾发动（每少执行一项得一个阴阳鱼，所以只执行划算的项）；
--     发动中的【火攻】挑最不值钱的牌对收益最高的敌人用，其他询问转交给各自的策略
tj207__fenxun:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.5,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "virtual_viewas" then
      local cards = ai.player:getCardIds("he")
      ai:sortCards(cards, "keep_value")
      if #cards == 0 then return nil end
      local card = Fk:cloneCard("fire_attack")
      card:addSubcard(cards[1])
      card.skillName = self.skill_name
      local best, best_val = nil, 0
      for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
        if ai:isEnemy(p) and ai.player:canUseTo(card, p) then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = { p }, card = card }
          end)
          if v > best_val then best, best_val = p, v end
        end
      end
      if not best then return nil end
      return { { cards[1] }, { best } }, best_val
    elseif ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    return { {}, {} }, 10
  end,
})

-- AI：手牌比体力上限少 2 张以上时调整手牌；手牌够 3 张且有敌人有手牌时用【火攻】；其余结束（换阴阳鱼）
tj207__fenxun:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if table.contains(choices, "tj207__fenxun_hand") and player:getHandcardNum() + 2 <= player.maxHp then
      return { "tj207__fenxun_hand" }, 1
    end
    if table.contains(choices, "tj207__fenxun_fire") and player:getHandcardNum() >= 3 and fireTarget(ai) then
      return { "tj207__fenxun_fire" }, 1
    end
    return { "tj207__fenxun_finish" }, 1
  end,
})

return tj207__fenxun
