
local baonue = fk.CreateSkill{
  name = "wzzz__baonue",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["wzzz__baonue"] = "暴虐",
  [":wzzz__baonue"] = "主公技，当其他群雄角色造成伤害后，你可以判定，若结果为♠，你回复1点体力并获得此判定牌。"..
  "游戏开始时，若场上没有其他群势力角色，你可以令一名其他角色变更势力至群。",

  ["#wzzz__baonue-choose"] = "暴虐：你可以令一名其他角色变更势力至群",

  ["$wzzz__baonue1"] = "哈哈哈哈哈哈~不愧是我的好部下！",
  ["$wzzz__baonue2"] = "杀得好，大大有赏！",
}

baonue:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baonue.name) and target and player ~= target and target.kingdom == "qun"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = baonue.name,
    }) then
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = baonue.name,
      pattern = ".|.|spade",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      room:recover({
        who = player,
        num = 1,
        recoverBy = target,
        skillName = baonue.name,
      })
    end
  end
})

baonue:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card.suit == Card.Spade and data.reason == baonue.name
      and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, baonue.name)
  end,
})

baonue:addEffect(fk.GameStart, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(baonue.name) and
      not table.find(player.room:getOtherPlayers(player, false), function (p)
        return p.kingdom == "qun"
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__baonue-choose",
      skill_name = baonue.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:changeKingdom(event:getCostData(self).tos[1], "qun")
  end,
})

return baonue