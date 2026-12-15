-- General: 神赵云 (tj364__shenzhaoyun) / Skill: 绝境 (tj364__juejing)
-- adapted from shzl/pkg/god/skills/g_juejing.lua (GPL-3.0)
local tj364__juejing = fk.CreateSkill {
  name = "tj364__juejing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj364__juejing"] = "绝境",
  [":tj364__juejing"] = "锁定技，你跳过摸牌阶段；你的手牌数始终为4。",

}

tj364__juejing:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(tj364__juejing.name) and player:getHandcardNum() ~= 4) then return end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            return true
          end
        end
      elseif move.to == player and move.toArea == Card.PlayerHand then
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local num = 4 - player:getHandcardNum()
    if num > 0 then
      player:drawCards(num, tj364__juejing.name)
    elseif num < 0 then
      room:askToDiscard(player, {
        min_num = -num,
        max_num = -num,
        include_equip = false,
        skill_name = tj364__juejing.name,
        cancelable = false,
      })
    end
  end,
})
tj364__juejing:addEffect(fk.EventPhaseChanging, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj364__juejing.name) and data.phase == Player.Draw and not data.skipped
  end,
  on_use = function (self, event, target, player, data)
    data.skipped = true
  end,
})

return tj364__juejing
