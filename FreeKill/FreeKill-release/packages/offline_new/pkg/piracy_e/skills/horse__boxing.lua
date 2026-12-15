local boxing = fk.CreateSkill {
  name = "horse__boxing",
  tags = { Skill.Compulsory },
  related_skills = { "horse__chongji" },
}

Fk:loadTranslationTable{
  ["horse__boxing"] = "薄幸",
  [":horse__boxing"] = "锁定技，当你成为其他角色使用牌的目标时，你进行判定，若结果不为<font color='red'>♥</font>，你弃置一张牌，"..
  "然后其他角色依次可以交给你一张牌；当你发动此技能至少两次后，你失去此技能并获得〖冲迹〗。",

  ["#horse__boxing-choose"] = "薄幸：你可以令一名角色获得此判定牌",
  ["#horse__boxing-give"] = "薄幸：你可以交给 %src 一张牌",
}

boxing:addEffect(fk.TargetConfirming, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(boxing.name) and
      data.from ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = boxing.name,
      pattern = ".|.|^heart",
    }
    room:judge(judge)
    if not player.dead and judge:matchPattern() then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = boxing.name,
        cancelable = false,
      })
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if player.dead then return end
        if not p:isNude() then
          local card = room:askToCards(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = boxing.name,
            prompt = "#horse__boxing-give:"..player.id,
            cancelable = true,
          })
          if #card > 0 then
            room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, boxing.name, nil, false, p)
          end
        end
      end
    end
    if player:usedSkillTimes(boxing.name, Player.HistoryGame) > 1 and not player.dead then
      room:handleAddLoseSkills(player, "-horse__boxing|horse__chongji", nil, true, false)
    end
  end,
})

return boxing
