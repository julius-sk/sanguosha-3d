-- General: 吕玲绮 (tj327__lvlingqi) / Skill: 妆戎 (tj327__zhuangrong)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhuangrong.lua (FreeKill community package, GPL-3.0)；觉醒条件和效果按图鉴版
local zhuangrong = fk.CreateSkill {
  name = "tj327__zhuangrong",
  related_skills = { "tj327__shenwei", "tj327__wushuang" },
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["tj327__zhuangrong"] = "妆戎",
  [":tj327__zhuangrong"] = "觉醒技，每回合结束时，若你的体力值与手牌数之差不小于3或者体力值与手牌数之和不大于3，你获得“神威”和“无双”，然后将体力回复至体力上限，并将手牌摸至体力上限。",
}

zhuangrong:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhuangrong.name) and player:usedSkillTimes(zhuangrong.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    local hp, n = player.hp, player:getHandcardNum()
    return math.abs(hp - n) >= 3 or hp + n <= 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "tj327__shenwei|tj327__wushuang")
    if player.dead then return end
    if player:isWounded() then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = zhuangrong.name,
      }
      if player.dead then return end
    end
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, zhuangrong.name)
    end
  end,
})

return zhuangrong
