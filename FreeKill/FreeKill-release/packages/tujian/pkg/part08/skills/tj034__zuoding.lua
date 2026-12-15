-- General: 族钟繇 (tj034__zuzhongyao) / Skill: 佐定 (tj034__zuoding)
-- adapted from yj/pkg/yj2015/skills/zuoding.lua (FreeKill community package, GPL-3.0)
local tj034__zuoding = fk.CreateSkill {
  name = "tj034__zuoding",
}

Fk:loadTranslationTable{
  ["tj034__zuoding"] = "佐定",
  [":tj034__zuoding"] = "当一名角色在其出牌阶段内使用黑桃牌指定目标后，若没有角色受到过伤害，你可以令其中的一个目标摸一张牌。",

  ["#tj034__zuoding-choose"] = "佐定：你可以令一名目标角色摸一张牌",

}

tj034__zuoding:addEffect(fk.TargetSpecified, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj034__zuoding.name) and target.phase == Player.Play and data.firstTarget and
      data.card.suit == Card.Spade and
      table.find(data.use.tos, function(p)
        return not p.dead
      end) and
      #player.room.logic:getActualDamageEvents(1, Util.TrueFunc, Player.HistoryPhase) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = tj034__zuoding.name,
      min_num = 1,
      max_num = 1,
      targets = data.use.tos,
      prompt = "#tj034__zuoding-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:drawCards(1, tj034__zuoding.name)
  end,
})

tj034__zuoding:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:drawCards(p, 1)
      end,
    })
  end,
})

return tj034__zuoding
