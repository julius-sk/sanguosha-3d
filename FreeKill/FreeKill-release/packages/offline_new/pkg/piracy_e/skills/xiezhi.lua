
local xiezhi = fk.CreateSkill {
  name = "ofl_shi__xiezhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__xiezhi"] = "挟志",
  [":ofl_shi__xiezhi"] = "锁定技，你的体力值或你令其他角色的体力值变化后，你获得X点蓄力点（X为本次变化值）；"..
  "若你蓄力点已满，你发动一次移去全部蓄力点的〖肆恣〗，然后你的手牌上限和使用【杀】的次数上限+1。",

  ["$ofl_shi__xiezhi1"] = "阻我大业之人，必以睚眦相报！",
  ["$ofl_shi__xiezhi2"] = "为成帝王之业，何忌些许反名！",
}

local U = require "packages.utility.utility"

xiezhi:addEffect(fk.HpChanged, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiezhi.name) and
      data.num ~= 0 then
      if target == player then
        return true
      else
        if data.num > 0 then
          if data.recoverEvent and data.recoverEvent.recoverBy == player then
            return true
          end
        else
          if data.damageEvent and data.damageEvent.from == player then
            return true
          elseif data.hpLostEvent and data.hpLostEvent.proposer == player then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = math.min(math.abs(data.num), player:getMark("skill_charge_max") - player:getMark("skill_charge"))
    U.skillCharged(player, n)
    if player.dead then return end
    if player:getMark("skill_charge_max") == player:getMark("skill_charge") then
      if player:getMark("skill_charge") > 0 then
        local skill = Fk.skills["ofl_shi__sizi"]
        skill.interaction = skill.interaction or {}
        skill.interaction.data = player:getMark("skill_charge")
        skill:onUse(room, {
          from = player,
          tos = {},
        })
        if player.dead then return end
      end
      room:addPlayerMark(player, MarkEnum.AddMaxCards)
      room:addPlayerMark(player, MarkEnum.SlashResidue)
    end
  end,
})

return xiezhi
