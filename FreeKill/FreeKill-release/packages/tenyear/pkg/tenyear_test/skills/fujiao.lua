
local fujiao = fk.CreateSkill {
  name = "fujiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["fujiao"] = "敷教",
  [":fujiao"] = "锁定技，有〖注经〗效果的角色使用被效果影响的牌时，你摸一张牌。"..
  "你阵亡时，你令至多三名角色获得一项〖注经〗效果，若已经执行过所有选项，改为选择两个选项。",

  ["#fujiao-choose"] = "敷教：令至多三名角色获得%arg项“注经”效果",

  ["$fujiao1"] = "",
  ["$fujiao2"] = "",
}

fujiao:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(fujiao.name) then
      if target:hasMark("@@zhujing_slash") and data.card.trueName == "slash" then
        return true
      end
      if target:hasMark("@@zhujing_jink") and data.card.trueName == "jink" then
        return true
      end
      if target:hasMark("@@zhujing_peach") and table.contains({ "peach", "analeptic" }, data.card.trueName) then
        return true
      end
      if target:hasMark("@@zhujing_trick") and data.card.type == Card.TypeTrick then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, fujiao.name)
  end,
})

fujiao:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fujiao.name, false, true)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = #player:getTableMark(fujiao.name) == 4 and 2 or 1
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#zhujing_active",
      prompt = "#fujiao-choose:::"..n,
      extra_data = {
        num = n,
      }
    })
    if success and dat then
      room:addSkill("zhujing")
      room:sortByAction(dat.targets)
      for _, p in ipairs(dat.targets) do
        for _, choice in ipairs(dat.interaction) do
          room:setPlayerMark(p, "@@"..choice, 1)
          if choice == "zhujing_jink" then
            room:handleAddLoseSkills(p, "zhujing_viewas&", nil, false, true)
          end
        end
      end
    end
  end,
})

return fujiao
