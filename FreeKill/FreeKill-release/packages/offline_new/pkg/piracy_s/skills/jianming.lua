
local jianming = fk.CreateSkill{
  name = "ofl__jianming",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__jianming"] = "剑鸣",
  [":ofl__jianming"] = "锁定技，当你使用【杀】时，你令目标角色选择一项：1.你摸一张牌；2.弃置一张牌。",

  ["#ofl__jianming-discard"] = "剑鸣：弃置一张牌，否则 %src 摸一张牌",
}

jianming:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianming.name) and
      data.card.trueName == "slash" and
      table.find(data.tos, function (p)
        return not p.dead
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if player.dead then return end
      if table.contains(data.tos, p) then
        if p:isNude() or
          #room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = jianming.name,
            prompt = "#ofl__jianming-discard:"..player.id,
            cancelable = true,
          }) == 0 then
          player:drawCards(1, jianming.name)
        end
      end
    end
  end,
})

return jianming
