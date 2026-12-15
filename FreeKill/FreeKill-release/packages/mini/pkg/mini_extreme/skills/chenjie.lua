local chenjie = fk.CreateSkill {
  name = "mini__chenjie",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["mini__chenjie"] = "沉节",
  [":mini__chenjie"] = "限定技，出牌阶段，你可以消耗3点<a href='mini_moulue'>谋略值</a>，令所有其他角色选择："..
  "1.当你下次受到伤害时，将此伤害转移给其；2.减1点体力上限。",

  ["#mini__chenjie"] = "沉节：消耗3点谋略值，令所有其他角色选择转移伤害或减1点体力上限！",
  ["mini__chenjie_damage"] = "%src下次受到伤害转移给你",
  ["@[list]mini__chenjie"] = "沉节",

  ["$mini__chenjie1"] = "",
  ["$mini__chenjie2"] = "",
}

local miniUtil = require "packages.mini.mini_util"

chenjie:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini__chenjie",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(chenjie.name, Player.HistoryGame) == 0 and
      player:getMark("@mini_moulue") > 2
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player, false) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    miniUtil.handleMoulue(player, -3)
    for _, target in ipairs(effect.tos) do
      if player.dead then return end
      if not target.dead then
        local choice = room:askToChoice(target, {
          choices = { "mini__chenjie_damage:"..player.id, "loseMaxHp" },
          skill_name = chenjie.name,
        })
        if choice == "loseMaxHp" then
          room:changeMaxHp(target, -1)
        else
          room:addTableMarkIfNeed(player, "@[list]mini__chenjie", target)
        end
      end
    end
  end,
})

chenjie:addEffect(fk.DetermineDamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@[list]mini__chenjie") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("@[list]mini__chenjie")
    mark = table.filter(player:getTableMark("@[list]mini__chenjie"), function (p)
      return not p.dead
    end)
    if #mark > 0 then
      local to = mark[1]
      table.remove(mark, 1)
      room:setPlayerMark(player, "@[list]mini__chenjie", #mark > 0 and mark or 0)
      local n = data.damage
      data:preventDamage()
      room:damage{
        from = data.from,
        to = to,
        damage = n,
        damageType = data.damageType,
        skillName = data.skillName,
        chain = data.chain,
        card = data.card,
      }
    else
      room:setPlayerMark(player, "@[list]mini__chenjie", 0)
    end
  end,
})

return chenjie
