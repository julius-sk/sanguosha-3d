-- General: 族吴苋 (tj156__zuwuxian)
-- Skill: 移荣 (tj156__yirong)
-- adapted from ol/pkg/menfa/skills/yirong.lua

local yirong = fk.CreateSkill{
  name = "tj156__yirong",
}

Fk:loadTranslationTable{
  ["tj156__yirong"] = "移荣",
  [":tj156__yirong"] = "出牌阶段限两次，你可以将手牌摸/弃至手牌上限并令你手牌上限-1/+1且本阶段下一次使用红色牌可以多选一个目标/伤害或回复值+1。",

  ["#tj156__yirong-discard"] = "移荣：弃置%arg张手牌，令你的手牌上限+1，本阶段下一张红色牌伤害或回复值+1",
  ["#tj156__yirong-draw"] = "移荣：摸%arg张牌，令你的手牌上限-1，本阶段下一张红色牌可以多选一个目标",
  ["@@tj156__yirong_target-phase"] = "移荣 目标+1",
  ["@@tj156__yirong_buff-phase"] = "移荣 数值+1",
  ["#tj156__yirong-target"] = "移荣：你可以为 %arg 额外指定一个目标",
}

yirong:addEffect("active", {
  anim_type = "drawcard",
  prompt = function(self, player)
    local x = player:getHandcardNum() - player:getMaxCards()
    if x > 0 then
      return "#tj156__yirong-discard:::"..x
    else
      return "#tj156__yirong-draw:::"..(-x)
    end
  end,
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedSkillTimes(yirong.name, Player.HistoryPhase) or -1
  end,
  target_num = 0,
  card_num = function(self, player)
    return math.max(0, player:getHandcardNum() - player:getMaxCards())
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(yirong.name, Player.HistoryPhase) < 2 and
      player:getHandcardNum() ~= player:getMaxCards()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < player:getHandcardNum() - player:getMaxCards() and
      table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if #effect.cards > 0 then
      room:addPlayerMark(player, MarkEnum.AddMaxCards, 1)
      room:setPlayerMark(player, "@@tj156__yirong_buff-phase", 1)
      room:throwCard(effect.cards, yirong.name, player, player)
    else
      local n = player:getMaxCards() - player:getHandcardNum()
      if n > 0 then
        room:addPlayerMark(player, MarkEnum.MinusMaxCards, 1)
        room:setPlayerMark(player, "@@tj156__yirong_target-phase", 1)
        player:drawCards(n, yirong.name)
      end
    end
  end,
})

-- next red card this phase: may add one target
yirong:addEffect(fk.AfterCardTargetDeclared, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj156__yirong_target-phase") > 0 and
      data.card.color == Card.Red
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj156__yirong_target-phase", 0)
    if data.card.type ~= Card.TypeBasic and not data.card:isCommonTrick() then return end
    local targets = data:getExtraTargets()
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = yirong.name,
      prompt = "#tj156__yirong-target:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #tos > 0 then
      data:addTarget(tos[1])
    end
  end,
})

-- next red card this phase: damage / recover value +1
yirong:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj156__yirong_buff-phase") > 0 and
      data.card.color == Card.Red
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj156__yirong_buff-phase", 0)
    data.additionalDamage = (data.additionalDamage or 0) + 1
    data.additionalRecover = (data.additionalRecover or 0) + 1
  end,
})

-- AI：手牌比上限少 ≥2 时摸到上限（上限-1 是代价，所以差 1 张不摸）；
-- 手牌比上限多 1~2 张时弃掉多出来的最不值钱的牌（弃牌阶段本来也要弃，还能上限+1），收益压得很低，
-- 让能用的牌先用。技能里的 askToChoosePlayers（额外目标）也会先找到这里，转交给那一层。
yirong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local diff = player:getHandcardNum() - player:getMaxCards()
    if diff <= -2 then return { {}, {} }, -diff * 30 end
    if diff >= 1 and diff <= 2 then
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value")
      if #cards < diff then return nil end
      return { table.slice(cards, 1, diff + 1), {} }, 1
    end
    return nil
  end,
})

-- 额外目标：伤害牌加敌人，其余（【桃】等）加队友；用推演挑收益最高的
yirong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local use_event = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not use_event then return {}, 0 end
    local card = use_event.data.card
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      min_num = 0, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end,
    }
  end,
})

return yirong
