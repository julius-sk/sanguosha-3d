-- General: 花鬘 (tj151__huaman) / Skill: 系力 (tj151__xili)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xili.lua (FreeKill community package, GPL-3.0)
local tj151__xili = fk.CreateSkill {
  name = "tj151__xili",
}

Fk:loadTranslationTable{
  ["tj151__xili"] = "系力",
  [":tj151__xili"] = "每回合限一次，当另一名拥有“系力”的角色于其回合内对除你与其之外的角色造成伤害时，你可以弃置一张牌，令此伤害+1，然后你与其各摸两张牌。",

  ["#tj151__xili-invoke"] = "系力：你可以弃置一张牌，令 %src 对 %dest 造成的伤害+1，并与 %src 各摸两张牌",

}

tj151__xili:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj151__xili.name) and target and target ~= player and
      target:hasSkill(tj151__xili.name, true, true) and player.room.current == target and
      data.to ~= player and data.to ~= target and not player:isNude() and
      player:usedSkillTimes(tj151__xili.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj151__xili.name,
      cancelable = true,
      prompt = "#tj151__xili-invoke:"..target.id..":"..data.to.id,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, {tos = {target}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj151__xili.name, player, player)
    data:changeDamage(1)
    if not player.dead then
      player:drawCards(2, tj151__xili.name)
    end
    if not target.dead then
      target:drawCards(2, tj151__xili.name)
    end
  end,
})

return tj151__xili
