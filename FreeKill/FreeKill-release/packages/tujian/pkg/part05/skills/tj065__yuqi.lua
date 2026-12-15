-- 曹金玉 (tj065__caojinyu) / 隅泣 (tj065__yuqi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yuqi.lua (FreeKill community package, GPL-3.0)

local tj065__yuqi = fk.CreateSkill {
  name = "tj065__yuqi",
  dynamic_desc = function(self, player)
    return "tj065__yuqi_inner:" .. player:getMark("tj065__yuqi1") ..
        ":" .. (player:getMark("tj065__yuqi2") + 2) ..
        ":" .. (player:getMark("tj065__yuqi3") + 1) ..
        ":" .. (player:getMark("tj065__yuqi4") + 1)
  end,
}

Fk:loadTranslationTable {
  ["tj065__yuqi"] = "隅泣",
  [":tj065__yuqi"] = "每回合限两次，当一名你与其距离不大于[0]的角色受到伤害后，你可以观看牌堆顶的[两]张牌，然后将其中至多[一]张牌交给此受伤角色，你获得其中至多[一]张牌，将其余的牌放回牌堆顶。（每项带[ ]的数值因技能效果而变更后至多为5）",

  [":tj065__yuqi_inner"] = "每回合限两次，当一名你与其距离不大于[{1}]的角色受到伤害后，你可以观看牌堆顶的[{2}]张牌，然后将其中至多[{3}]张牌交给此受伤角色，你获得其中至多[{4}]张牌，将其余的牌放回牌堆顶。（每项带[ ]的数值因技能效果而变更后至多为5）",

  ["@tj065__yuqi"] = "隅泣",
  ["tj065__yuqi1"] = "距离",
  ["tj065__yuqi2"] = "观看牌数",
  ["tj065__yuqi3"] = "交给受伤角色牌数",
  ["tj065__yuqi4"] = "自己获得牌数",
  ["#tj065__yuqi"] = "隅泣：请分配卡牌，余下的牌置于牌堆顶",

}

tj065__yuqi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  times = function(self, player)
    return 2 - player:usedSkillTimes(tj065__yuqi.name, Player.HistoryTurn)
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj065__yuqi.name) and not target.dead and
        player:usedSkillTimes(tj065__yuqi.name, Player.HistoryTurn) < 2 and
        player:distanceTo(target) <= player:getMark("tj065__yuqi1")
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
          skill_name = tj065__yuqi.name,
        }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(player, { target })
    local n1, n2, n3 = player:getMark("tj065__yuqi2") + 2, player:getMark("tj065__yuqi3") + 1, player:getMark("tj065__yuqi4") + 1
    if n1 < 2 and n2 < 1 and n3 < 1 then return end
    local cards = room:getNCards(n1)
    room:turnOverCardsFromDrawPile(player, cards, tj065__yuqi.name, false)
    local result = room:askToArrangeCards(player, {
      skill_name = tj065__yuqi.name,
      card_map = {
        cards,
        "Top", target.general, player.general
      },
      prompt = "#tj065__yuqi",
      box_size = 0,
      max_limit = { n1, n2, n3 },
      min_limit = { 0, 1, 1 }
    })
    local top, bottom = result[2], result[3]
    local moveInfos = {}
    if #top > 0 then
      table.insert(moveInfos, {
        ids = top,
        to = target,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonGive,
        proposer = player,
        skillName = tj065__yuqi.name,
        moveVisible = false,
        visiblePlayers = player,
      })
    end
    if #bottom > 0 then
      table.insert(moveInfos, {
        ids = bottom,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        moveVisible = false,
        skillName = tj065__yuqi.name,
      })
    end
    room:moveCards(table.unpack(moveInfos))
    room:returnCardsToDrawPile(player, cards, tj065__yuqi.name, "top", false)
  end,
})

tj065__yuqi:addAcquireEffect(function(self, player, is_start)
  local room = player.room
  room:setPlayerMark(player, "tj065__yuqi1", 0)
  room:setPlayerMark(player, "tj065__yuqi2", 0)
  room:setPlayerMark(player, "tj065__yuqi3", 0)
  room:setPlayerMark(player, "tj065__yuqi4", 0)
  room:setPlayerMark(player, "@" .. self.name, { 0, 2, 1, 1 })
end)

tj065__yuqi:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "tj065__yuqi1", 0)
  room:setPlayerMark(player, "tj065__yuqi2", 0)
  room:setPlayerMark(player, "tj065__yuqi3", 0)
  room:setPlayerMark(player, "tj065__yuqi4", 0)
  room:setPlayerMark(player, "@" .. self.name, 0)
end)

tj065__yuqi:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj065__yuqi
