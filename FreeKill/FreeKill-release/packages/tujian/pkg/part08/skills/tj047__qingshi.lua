-- General: 辛宪英 (tj047__xinxianying) / Skill: 清识 (tj047__qingshi)
-- adapted from offline_new/pkg/piracy_e/skills/qingshix.lua (FreeKill community package, GPL-3.0)
local qingshix = fk.CreateSkill {
  name = "tj047__qingshi",
}

Fk:loadTranslationTable{
  ["tj047__qingshi"] = "清识",
  [":tj047__qingshi"] = "当你受到伤害后，你可以选择一名角色并确认其身份，然后若你与其阵营：相同，你与其各摸一张牌；不同，你弃置你与其各一张牌。",

  ["#tj047__qingshi-choose"] = "清识：观看一名角色的身份牌，若与其阵营相同则各摸一张牌，否则你弃置双方各一张牌",

}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      prompt = "#tj047__qingshi-choose",
      skill_name = qingshix.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to, audio_index = player:isFriend(to[1]) and table.random { 1, 2 } or table.random { 3, 4 } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMarkIfNeed(player, qingshix.name, to)
    if player:isFriend(to) then
      player:drawCards(1, qingshix.name)
      if not to.dead then
        to:drawCards(1, qingshix.name)
      end
    else
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = qingshix.name,
        cancelable = false,
      })
      if not to:isNude() then
        local id = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = qingshix.name,
        })
        room:throwCard(id, qingshix.name, to, player)
      end
    end
  end,
}

qingshix:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingshix.name)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

qingshix:addEffect("visibility", {
  role_visible = function (self, player, target)
    if table.contains(player:getTableMark(qingshix.name), target) then
      return true
    end
  end,
})

-- AI：选手牌最少的队友（含自己），阵营相同各摸一张
qingshix:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return qingshix
