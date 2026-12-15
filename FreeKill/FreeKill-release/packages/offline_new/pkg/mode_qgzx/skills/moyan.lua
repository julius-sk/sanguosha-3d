
local moyan = fk.CreateSkill {
  name = "moyan",
}

Fk:loadTranslationTable{
  ["moyan"] = "魔炎",
  [":moyan"] = "当你于回合外失去牌后，你可以判定，若为红色，你对一名其他角色造成2点火焰伤害。",

  ["#moyan-invoke"] = "魔炎：你可以判定，若为红色，对一名其他角色造成2点火焰伤害",
  ["#moyan-choose"] = "魔炎：对一名其他角色造成2点火焰伤害",
}

moyan:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(moyan.name) and player.room:getCurrent() ~= player then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moyan.name,
      prompt = "#moyan-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = moyan.name,
      pattern = ".|.|red",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead and #room:getOtherPlayers(player, false) > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 1,
        prompt = "#moyan-choose",
        skill_name = moyan.name,
        cancelable = false,
      })[1]
      room:damage{
        from = player,
        to = to,
        damage = 2,
        damageType = fk.FireDamage,
        skillName = moyan.name,
      }
    end
  end,
})

moyan:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:judge({
        who = ai.player,
        reason = self.skill_name,
        pattern = ".|.|red",
      })
    end) >= 0
  end,
})

moyan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:damage({
          from = ai.player,
          to = p,
          damage = 2,
          damageType = fk.FireDamage,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return moyan
