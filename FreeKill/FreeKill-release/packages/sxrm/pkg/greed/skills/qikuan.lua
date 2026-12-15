
local qikuan = fk.CreateSkill{
  name = "qikuan",
}

Fk:loadTranslationTable{
  ["qikuan"] = "乞宽",
  [":qikuan"] = "未受伤其他角色结束阶段，其可以弃置两张基本牌令你获得1点蓄力点；然后你可以令其加1点体力上限。",

  ["#qikuan-invoke"] = "乞宽：你可以弃置两张基本牌，令 %src 获得1点蓄力点",
  ["#qikuan-ask"] = "乞宽：是否令 %dest 加1点体力上限？",
}

local U = require "packages.utility.utility"

qikuan:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(self) and target.phase == Player.Finish and
      not target:isWounded() and target:getHandcardNum() > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(target, {
      min_num = 2,
      max_num = 2,
      include_equip = false,
      skill_name = qikuan.name,
      cancelable = true,
      pattern = ".|.|.|.|.|basic",
      prompt = "#qikuan-invoke:" .. player.id,
      skip = true
    })
    if #cards > 0 then
      room:doIndicate(target, { player })
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, qikuan.name, target, target)
    if player.dead then return end
    U.skillCharged(player, 1)
    if not player.dead and not target.dead and
      room:askToSkillInvoke(player, {
        skill_name = qikuan.name,
        prompt = "#qikuan-ask::"..target.id,
      }) then
      room:changeMaxHp(target, 1)
    end
  end,
})

return qikuan
