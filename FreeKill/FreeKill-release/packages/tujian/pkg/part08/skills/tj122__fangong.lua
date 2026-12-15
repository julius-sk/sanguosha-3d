-- General: 谋王平 (tj122__mouwangping)
-- Skill: 返攻 (tj122__fangong)
-- adapted from tenyear/pkg/tenyear_mou/skills/fangong.lua

local fangong = fk.CreateSkill({
  name = "tj122__fangong",
  tags = { Skill.Limited },
})

Fk:loadTranslationTable{
  ["tj122__fangong"] = "返攻",
  [":tj122__fangong"] = "限定技，出牌阶段，你可以将体力值回复至上限并摸五张牌。当你因“诱夷”失去的体力值和牌数的总和每累计达到7后，此技能视为未发动过。",

  ["#tj122__fangong"] = "返攻：回复体力至体力上限，摸五张牌",
  ["@tj122__fangong"] = "返攻",

}

fangong:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj122__fangong",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(fangong.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, "@tj122__fangong", 7)
    if player:isWounded() then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = fangong.name,
      }
    end
    if player.dead then return end
    player:drawCards(5, fangong.name)
  end,
})

-- 限定技（可被诱夷重置）：损失≥2 体力、或只剩1点体力、或受伤且手牌≤1 时用
fangong:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    local p = ai.player
    local lost = p:getLostHp()
    if lost >= 2 or (lost >= 1 and (p.hp == 1 or p:getHandcardNum() <= 1)) then
      return { {}, {} }, ai:getBenefitOfEvents(function(logic)
        logic:recover { who = p, num = lost, recoverBy = p, skillName = self.skill_name }
        logic:drawCards(p, 5, self.skill_name)
      end)
    end
  end,
})

fangong:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj122__fangong", 0)
end)

return fangong
