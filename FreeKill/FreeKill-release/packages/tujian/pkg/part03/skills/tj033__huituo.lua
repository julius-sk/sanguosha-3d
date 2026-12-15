-- General: tj033__jiecaorui (界曹叡)  Skill: 恢拓
-- adapted from yj/pkg/yj2015/skills/huituo.lua (FreeKill community package, GPL-3.0)

local tj033__huituo = fk.CreateSkill {
  name = "tj033__huituo",
}

Fk:loadTranslationTable{
  ["tj033__huituo"] = "恢拓",
  [":tj033__huituo"] = "当你受到伤害后，你可以令一名角色判定，若结果为：红色，其回复1点体力；黑色，其摸X张牌（X为伤害值+1）。",

  ["#tj033__huituo-choose"] = "恢拓：你可以令一名角色判定，红色其回复1点体力，黑色其摸牌",

}

tj033__huituo:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = tj033__huituo.name,
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      prompt = "#tj033__huituo-choose",
      cancelable = true,
    })
    if #to > 0 then
    event:setCostData(self, {tos = to})
    return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local judge = {
      who = to,
      reason = tj033__huituo.name,
      pattern = ".",
    }
    room:judge(judge)
    if to.dead then return end
    if judge.card.color == Card.Red then
      if to:isWounded() then
        room:recover{
          who = to,
          num = 1,
          recoverBy = player,
          skillName = tj033__huituo.name,
        }
      end
    elseif judge.card.color == Card.Black then
      to:drawCards(data.damage + 1, tj033__huituo.name)
    end
  end,
})

tj033__huituo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    local data = ai.room.logic:getCurrentEvent().data
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        local card = Fk:getCardById(Fk:currentRoom().draw_pile[1] or 1)
        logic:judge({
          who = ai.player,
          reason = self.skill_name,
          pattern = ".",
        })
        if card then
          if card:matchPattern(".|.|black") then
            logic:drawCards(p, data.damage + 1)
          elseif card:matchPattern(".|.|red") then
            logic:recover{
              who = p,
              num = 1,
              recoverBy = ai.player,
            }
          end
        end
      end,
    })
  end,
})

return tj033__huituo
