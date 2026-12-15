
local lianjie = fk.CreateSkill {
  name = "ofl__lianjie",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryTurn] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["ofl__lianjie"] = "连捷",
  [":ofl__lianjie"] = "每回合每名角色限一次，当你使用手牌中点数最小的牌指定目标后，你可以展示所有手牌，"..
  "然后观看一名角色的手牌并将其中点数最小的一张置于牌堆底。若如此做，你将手牌摸至体力上限并展示，本回合使用以此法摸到的牌无距离次数限制。",

  ["#ofl__lianjie-invoke"] = "连捷：你可以展示所有手牌，然后观看一名角色手牌并将最小的一张置于牌堆底，你摸牌至体力上限",
  ["#ofl__lianjie-choose"] = "连捷：选择一名角色，观看其手牌并将最小的一张置于牌堆底",
  ["#ofl__lianjie-ask"] = "连捷：请选择其中一张点数最小的牌置于牌堆底",
  ["@@ofl__lianjie-inhand-turn"] = "连捷",

  ["$ofl__lianjie1"] = "千军犁庭，定一十五州、夷三十六方！",
  ["$ofl__lianjie2"] = "潜夜勒兵，鸡鸣驰阵，不破敌军，誓不回转！",
}

lianjie:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianjie.name) and data.firstTarget and
      data.use:isUsingHandcard(player) and not player:isKongcheng() and
      not table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id).number < data.card.number
      end) and
      data.card.number > 0 and data.card.number < 14 and
      table.find(player.room:getAlivePlayers(false), function (p)
        return not p:isKongcheng() and lianjie:withinBranchTimesLimit(player, tostring(p.id), Player.HistoryTurn)
      end)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = lianjie.name,
      prompt = "#ofl__lianjie-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:showCards(player:getCardIds("h"))
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return not p:isKongcheng() and lianjie:withinBranchTimesLimit(player, tostring(p.id), Player.HistoryTurn)
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = lianjie.name,
      prompt = "#ofl__lianjie-choose",
      cancelable = false,
    })[1]
    player:addSkillBranchUseHistory(lianjie.name, tostring(to.id), 1)
    local cards = table.filter(to:getCardIds("h"), function (id)
      return table.every(to:getCardIds("h"), function (id2)
        return Fk:getCardById(id).number <= Fk:getCardById(id2).number
      end)
    end)
    local card = room:askToChooseCards(player, {
      target = to,
      min = 1,
      max = 1,
      flag = { card_data = { { to:toLogString(), to:getCardIds("h") } } },
      skill_name = lianjie.name,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#ofl__lianjie-ask",
    })
    room:moveCards {
      ids = card,
      from = to,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonJustMove,
      skillName = lianjie.name,
      proposer = player,
      moveVisible = true,
      drawPilePosition = -1
    }
    if player.dead then return end
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, lianjie.name, nil, "@@ofl__lianjie-inhand-turn")
    end
  end,
})

lianjie:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and #Card:getIdList(data.card) == 1 and
      Fk:getCardById(Card:getIdList(data.card)[1], true):getMark("@@ofl__lianjie-inhand-turn") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end
})

lianjie:addEffect("targetmod", {
  bypass_times = function(self, player, skill_name, scope, card, to)
    return card and card:getMark("@@ofl__lianjie-inhand-turn") > 0
  end,
  bypass_distances = function(self, player, skill_name, card)
    return card and card:getMark("@@ofl__lianjie-inhand-turn") > 0
  end,
})

local AI = Fk.Ltk.AI
lianjie:addAI(AI.reuse("lianjie", AI.ChoosePlayersStrategy))

return lianjie
