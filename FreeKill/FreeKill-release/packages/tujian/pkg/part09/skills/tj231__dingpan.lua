-- General: 谋步骘 (tj231__moubuzhi) / Skill: 定叛
-- original
local dingpan = fk.CreateSkill {
  name = "tj231__dingpan",
}

Fk:loadTranslationTable{
  ["tj231__dingpan"] = "定叛",
  [":tj231__dingpan"] = "每轮限一次，其他角色的回合开始时，你可以秘密选择任意种牌的类别，然后本回合结束时，你获得其X张牌并防止其本轮下一次对你造成的伤害（X为其本回合使用牌的类别与你选择的类别相同的数量），然后你与其各对对方造成Y次1点伤害（Y为你选择的类别中其本回合未使用的类别数）。若X与你选择的类别数相同，本轮此技能发动次数上限+1。",

  ["#tj231__dingpan-invoke"] = "定叛：你可以秘密选择任意种牌的类别，预测 %dest 本回合使用牌的类别",
  ["#tj231__dingpan-prey"] = "定叛：获得 %dest %arg张牌",
  ["#tj231__dingpanReveal"] = "%from 的“定叛”选择了 %arg",
  ["@@tj231__dingpan_prevent-round"] = "定叛 防伤",
}

local allTypes = { "basic", "trick", "equip" }

dingpan:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(dingpan.name) and not target.dead and
      player:getMark("tj231__dingpan_used-round") < 1 + player:getMark("tj231__dingpan_extra-round")
  end,
  on_cost = function(self, event, target, player, data)
    local choices = player.room:askToChoices(player, {
      choices = allTypes,
      min_num = 1,
      max_num = 3,
      skill_name = dingpan.name,
      prompt = "#tj231__dingpan-invoke::"..target.id,
      cancelable = true,
    })
    if choices and #choices > 0 then
      event:setCostData(self, {tos = {target}, choice = choices})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "tj231__dingpan_used-round", 1)
    -- hidden mark (no "@" prefix): not displayed to anyone
    room:setPlayerMark(player, "tj231__dingpan_types-turn", event:getCostData(self).choice)
  end,
})

dingpan:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and not player.dead and #player:getTableMark("tj231__dingpan_types-turn") > 0
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, {tos = {target}})
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local chosen = player:getTableMark("tj231__dingpan_types-turn")
    room:setPlayerMark(player, "tj231__dingpan_types-turn", 0)
    room:sendLog{
      type = "#tj231__dingpanReveal",
      from = player.id,
      arg = table.concat(table.map(chosen, function(s) return Fk:translate(s) end), "、"),
      toast = true,
    }
    local used = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.from == target then
        table.insertIfNeed(used, use.card:getTypeString())
      end
      return false
    end, Player.HistoryTurn)
    local x = #table.filter(chosen, function(t) return table.contains(used, t) end)
    local y = #chosen - x
    if x > 0 then
      if not target.dead and not target:isNude() then
        local n = math.min(x, #target:getCardIds("he"))
        local cards = room:askToChooseCards(player, {
          target = target,
          min = n,
          max = n,
          flag = "he",
          skill_name = dingpan.name,
          prompt = "#tj231__dingpan-prey::"..target.id..":"..n,
        })
        if #cards > 0 then
          room:obtainCard(player, cards, false, fk.ReasonPrey, player, dingpan.name)
        end
      end
      if not target.dead and not player.dead then
        room:addTableMarkIfNeed(target, "@@tj231__dingpan_prevent-round", player.id)
      end
    end
    if y == 0 then
      room:addPlayerMark(player, "tj231__dingpan_extra-round", 1)
    end
    for _ = 1, y do
      if player.dead or target.dead then break end
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = dingpan.name,
      }
      if player.dead or target.dead then break end
      room:damage{
        from = target,
        to = player,
        damage = 1,
        skillName = dingpan.name,
      }
    end
  end,
})

-- prevent the next damage the marked player would deal to the owner this round
dingpan:addEffect(fk.DamageCaused, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target and data.to == player and
      table.contains(target:getTableMark("@@tj231__dingpan_prevent-round"), player.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:removeTableMark(target, "@@tj231__dingpan_prevent-round", player.id)
    data:preventDamage()
  end,
})

-- AI（简化，不做真正的预测）：只对有至少两张手牌的敌人发动，只押「基本牌」——
-- 这样几乎总能猜中：拿一张牌、防一次伤害、本轮次数+1，且不会触发互相伤害；对队友不发动
dingpan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local to = ai.room.current
    if to and to ~= ai.player and ai:isEnemy(to) and to:getHandcardNum() >= 2 and
      table.contains(ai.data[1], "basic") then
      return { "basic" }, 1
    end
    return {}, 0
  end,
})

return dingpan
