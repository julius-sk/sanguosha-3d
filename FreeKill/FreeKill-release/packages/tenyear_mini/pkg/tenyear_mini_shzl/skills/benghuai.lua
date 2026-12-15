
local benghuai = fk.CreateSkill {
  name = "ty_m__benghuai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__benghuai"] = "崩坏",
  [":ty_m__benghuai"] = "锁定技，结束阶段，若你不是体力值最小的角色，你选择一项：1.失去1点体力；2.减1点体力上限并摸两张牌。",

  ["ty_m__benghuai_draw"] = "减1点体力上限，摸两张牌",

  ["$ty_m__benghuai1"] = "我是不是该减肥了？",
  ["$ty_m__benghuai2"] = "呃……",
}

benghuai:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(benghuai.name) and player.phase == Player.Finish and
      table.find(player.room.alive_players, function(p)
        return p.hp < player.hp
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "loseHp", "ty_m__benghuai_draw" },
      skill_name = benghuai.name,
    })
    if choice == "loseHp" then
      room:loseHp(player, 1, benghuai.name)
    else
      room:changeMaxHp(player, -1)
      if not player.dead then
        player:drawCards(2, benghuai.name)
      end
    end
  end,
})

return benghuai
