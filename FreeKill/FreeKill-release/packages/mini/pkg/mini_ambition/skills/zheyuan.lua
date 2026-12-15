
local zheyuan = fk.CreateSkill {
  name = "zheyuan",
  tags = { Skill.Ambition, Skill.Compulsory },
}

---@type miniUtil
local miniUtil = require "packages.mini.mini_util"

Fk:loadTranslationTable{
  ["zheyuan"] = "折愿",
  [":zheyuan"] = "<a href='AmbitionSkill'>移志技</a>，锁定技，当你死亡时，你令杀死你的角色："..
  "昔：将所有手牌交给你选择的一名角色；今：获得每名其他角色区域里的一张牌。你于“襄智”角色的回合内受到伤害时，其令你移志。",

  [miniUtil.getAmbitionMarkFullName(zheyuan.name)] = "折愿",
  ["#zheyuan-choose"] = "折愿：令 %dest 将所有手牌交给你选择的角色",
  ["#zheyuan-prey"] = "折愿：获得 %dest 一张牌",

  ["$zheyuan1"] = "",
  ["$zheyuan2"] = "",
}

zheyuan:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zheyuan.name, false, true) and
      data.killer and not data.killer.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.killer } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if miniUtil.getAmbitionSkillState(player, zheyuan.name) == miniUtil.AmbitionPast then
      local targets = room:getOtherPlayers(player, false)
      table.removeOne(targets, data.killer)
      if data.killer:isKongcheng() or #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#zheyuan-choose::"..data.killer.id,
        skill_name = zheyuan.name,
        cancelable = false,
      })[1]
      room:moveCardTo(data.killer:getCardIds("h"), Card.PlayerHand, to, fk.ReasonGive, zheyuan.name, nil, false, data.killer)
    else
      for _, p in ipairs(room:getOtherPlayers(data.killer)) do
        if p ~= player and not p.dead and not p:isAllNude() then
          local id = room:askToChooseCard(data.killer, {
            target = p,
            flag = "hej",
            skill_name = zheyuan.name,
            prompt = "#zheyuan-prey::"..p.id,
          })
          room:moveCardTo(id, Card.PlayerHand, data.killer, fk.ReasonPrey, zheyuan.name, nil, false, data.killer)
          if data.killer.dead then return end
        end
      end
    end
  end
})

zheyuan:addEffect(fk.Damaged, {
  anim_type = "switch",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@[chara]xiangzhi-round") ~= 0 and
      player.room:getCurrent() and player.room:getCurrent().id == player:getMark("@[chara]xiangzhi-round") and
      miniUtil.canChangeAmbition(player, zheyuan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    miniUtil.changeAmbition(player, zheyuan.name)
  end,
})

zheyuan:addAcquireEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, zheyuan.name)
end)

zheyuan:addLoseEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, zheyuan.name, true)
end)

return zheyuan
