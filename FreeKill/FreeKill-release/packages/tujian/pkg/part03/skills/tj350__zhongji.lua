-- General: tj350__zhangmancheng (张曼成)  Skill: 螽集
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhongji.lua

local tj350__zhongji = fk.CreateSkill {
  name = "tj350__zhongji",
}

Fk:loadTranslationTable{
  ["tj350__zhongji"] = "螽集",
  [":tj350__zhongji"] = "当你使用牌时，若你没有与此牌花色相同的手牌，你可以将手牌摸至体力上限，然后弃置X张牌（X为你本回合发动此技能的次数）。",
}

tj350__zhongji:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj350__zhongji.name) and
      not table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).suit == data.card.suit
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getHandcardNum() < player.maxHp then
      player:drawCards(player.maxHp - player:getHandcardNum(), tj350__zhongji.name)
    end
    if player.dead then return end
    local n = player:usedSkillTimes(tj350__zhongji.name, Player.HistoryTurn)
    room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = tj350__zhongji.name,
      cancelable = false,
    })
  end,
})

-- AI：摸的牌比之后要弃的牌多才发动（弃牌用默认弃牌AI，先弃不值钱的）。
tj350__zhongji:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local p = ai.player
    local draw = p.maxHp - p:getHandcardNum()
    local discard = p:usedSkillTimes(self.skill_name, Player.HistoryTurn) + 1
    return draw > discard
  end,
})

return tj350__zhongji
