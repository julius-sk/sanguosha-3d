
local bachao = fk.CreateSkill {
  name = "sxfy__bachao",
}

Fk:loadTranslationTable{
  ["sxfy__bachao"] = "霸朝",
  [":sxfy__bachao"] = "出牌阶段开始时，你可以<a href='#RuMoDesc'><font color='red'>入魔</font></a>，"..
  "令所有其他角色展示并交给你一张牌，然后你对未以此法交给你非基本牌的角色各造成1点伤害，。",

  ["#sxfy__bachao-invoke"] = "霸朝：你可以入魔，令所有其他角色交给你一张牌，你对未交给你非基本牌的角色各造成1点伤害",
  ["#sxfy__bachao-give"] = "霸朝：请交给 %src 一张牌，若不为非基本牌则受到伤害",
}

bachao:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bachao.name) and player.phase == Player.Play and
      not player:hasSkill("#rumo", true)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = bachao.name,
      prompt = "#sxfy__bachao-invoke",
    }) then
      event:setCostData(self, { tos = room:getOtherPlayers(player) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "#rumo", nil, false, true)
    local targets = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        if p:isNude() then
          table.insert(targets, p)
        else
          local card = room:askToCards(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = bachao.name,
            cancelable = false,
            prompt = "#sxfy__bachao-give:"..player.id,
          })
          if Fk:getCardById(card[1]).type == Card.TypeBasic then
            table.insert(targets, p)
          end
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, bachao.name, nil, true, p)
          if player.dead then return end
        end
      end
    end
    if #targets > 0 then
      for _, p in ipairs(targets) do
        if not p.dead then
          room:damage{
            from = player,
            to = p,
            damage = 1,
            skillName = bachao.name,
          }
        end
      end
    end
  end,
})

return bachao
