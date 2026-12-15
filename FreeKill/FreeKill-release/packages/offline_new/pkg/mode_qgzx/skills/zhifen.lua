
local zhifen = fk.CreateSkill {
  name = "zhifen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhifen"] = "炙焚",
  [":zhifen"] = "锁定技，准备阶段，你选择一名其他角色，获得其一张手牌（没有则不获得），并对其造成1点火焰伤害。",

  ["#zhifen-choose"] = "炙焚：获得一名其他角色的一张手牌，并对其造成1点火焰伤害",

  ["$zhifen"] = "焚身燃躯，日炙火烧。",
}

zhifen:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhifen.name) and player.phase == Player.Start and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#zhifen-choose",
      skill_name = zhifen.name,
      cancelable = false,
    })[1]
    if not to:isKongcheng() then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "h",
        skill_name = zhifen.name,
      })
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, zhifen.name, nil, false, player)
    end
    if not to.dead then
      room:damage{
        from = player,
        to = to,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = zhifen.name,
      }
    end
  end,
})

zhifen:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        local ret, _ = ai:askToChooseCards({
          cards = p:getCardIds("h"),
          skill_name = self.skill_name,
          data = {
            toArea = Card.PlayerHand,
            target = ai.player,
            reason = fk.ReasonPrey,
            proposer = ai.player,
          }
        })
        logic:obtainCard(ai.player, ret, false, fk.ReasonPrey, ai.player, self.skill_name)
        logic:damage({
          from = ai.player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return zhifen
