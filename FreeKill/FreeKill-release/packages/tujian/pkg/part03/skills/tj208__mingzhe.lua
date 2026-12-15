-- General: tj208__mouzhugejin (谋诸葛瑾)  Skill: 明哲
-- adapted from mobile/pkg/mobile_mougong/skills/mingzhe.lua (FreeKill community package, GPL-3.0)

local mingzhe = fk.CreateSkill({
  name = "tj208__mingzhe",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["tj208__mingzhe"] = "明哲",
  [":tj208__mingzhe"] = "锁定技，每轮限三次，当你于回合外失去牌时，你选择一名角色，若其有蓄力技，其获得1点蓄力点；若你失去的牌中有非基本牌，其摸一张牌。",

  ["#tj208__mingzhe_draw-choose"] = "明哲：选择一名角色，若其有蓄力技则其获得1点蓄力点，摸一张牌",
  ["#tj208__mingzhe-choose"] = "明哲：选择一名角色，若其有蓄力技则其获得1点蓄力点",
  ["tj208__mingzhe_has_charge"] = "有蓄力技",

}

local U = require "packages.utility.utility"

mingzhe:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  times = function (self, player)
    return 3 - player:usedSkillTimes(mingzhe.name, Player.HistoryRound)
  end,
  can_trigger = function(self, event, target, player, data)
    if
      player:hasSkill(mingzhe.name) and
      player.phase == Player.NotActive and
      player:usedSkillTimes(mingzhe.name, Player.HistoryRound) < 3
    then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Player.Hand or info.fromArea == Player.Equip then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = mingzhe.name
    local room = player.room
    local draw = false
    for _, move in ipairs(data) do
      if
        move.from == player and
        table.find(
          move.moveInfo,
          function(info)
            return (info.fromArea == Player.Hand or info.fromArea == Player.Equip) and Fk:getCardById(info.cardId).type ~= Card.TypeBasic
          end
        )
      then
        draw = true
        break
      end
    end

    local tos = room:askToChoosePlayers(
      player,
      {
        targets = room:getAlivePlayers(false),
        min_num = 1,
        max_num = 1,
        prompt = draw and "#tj208__mingzhe_draw-choose" or "#tj208__mingzhe-choose",
        skill_name = skillName,
        cancelable = false,
        target_tip_name = "tj208__mingzhe",
      }
    )
    local to = tos[1]
    U.skillCharged(to, 1)
    if draw then
      to:drawCards(1, skillName)
    end
  end,
})

-- AI（锁定技，但要选人）：选有蓄力技的友方（通常是自己），否则手牌最少的友方。
mingzhe:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_s
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then
        local charge = table.find(p:getSkillNameList(), function(s)
          return Fk.skills[s] and Fk.skills[s]:hasTag(Skill.Charge)
        end) ~= nil
        local s = (charge and 100 or 0) - p:getHandcardNum()
        if not best_s or s > best_s then best, best_s = p, s end
      end
    end
    best = best or ai.player
    return { best }, 1
  end,
})

Fk:addTargetTip{
  name = "tj208__mingzhe",
  target_tip = function(_, _, to_select)
    if table.find(to_select:getSkillNameList(), function(s) return Fk.skills[s]:hasTag(Skill.Charge) end) then
      return "tj208__mingzhe_has_charge"
    end
  end,
}

return mingzhe
