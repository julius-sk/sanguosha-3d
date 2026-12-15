-- 谋王基 (tj041__mouwangji) / 奇制 (tj041__qizhi)
-- adapted from shzl/pkg/shadow/skills/qizhi.lua (FreeKill community package, GPL-3.0)

local tj041__qizhi = fk.CreateSkill {
  name = "tj041__qizhi",
}

Fk:loadTranslationTable{
  ["tj041__qizhi"] = "奇制",
  [":tj041__qizhi"] = "当你使用基本牌或锦囊牌指定目标后，你可以弃置不是此牌目标的一名角色的一张牌，然后该角色摸一张牌。",

  ["@tj041__qizhi-turn"] = "奇制",
  ["#tj041__qizhi-choose"] = "奇制：你可以弃置一名角色一张牌，然后其摸一张牌",

}

tj041__qizhi:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj041__qizhi.name) and
      data.firstTarget and data.card.type ~= Card.TypeEquip and
      table.find(player.room.alive_players, function (p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p:isNude() and not table.contains(data.use.tos, p)
    end)
    if table.contains(targets, player) and
      not table.find(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end) then
      table.removeOne(targets, player)
    end
    if #targets == 0 then
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj041__qizhi.name,
        pattern = "false",
        prompt = "#tj041__qizhi-choose",
        cancelable = true,
      })
    else
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = tj041__qizhi.name,
        prompt = "#tj041__qizhi-choose",
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj041__qizhi-turn", 1)
    local to = event:getCostData(self).tos[1]
    -- record distinct targets this turn; a new target changes the rhyme of tj041__qiaozhan
    if room:addTableMarkIfNeed(player, "tj041__qizhi_targets-turn", to.id) and
      player:hasSkill("tj041__qiaozhan", true) then
      room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. "tj041__qiaozhan",
        player:getSwitchSkillState("tj041__qiaozhan", true))
      room:notifySkillInvoked(player, "tj041__qiaozhan", "switch")
      player:setSkillUseHistory("tj041__qiaozhan", 0, Player.HistoryPhase)
    end
    if to == player then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = tj041__qizhi.name,
        cancelable = false,
      })
    else
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = tj041__qizhi.name,
      })
      room:throwCard(id, tj041__qizhi.name, to, player)
    end
    if not to.dead then
      to:drawCards(1, tj041__qizhi.name)
    end
  end,
})

tj041__qizhi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        local ret, _ = ai:askToChooseCards({
          cards = p:getCardIds("he"),
          skill_name = self.skill_name,
          data = {
            toArea = Card.DiscardPile,
            reason = fk.ReasonDiscard,
            proposer = ai.player,
          }
        })
        logic:throwCard(ret, self.skill_name, p, ai.player)
        logic:drawCards(p, 1)
      end,
    })
  end,
})

return tj041__qizhi
