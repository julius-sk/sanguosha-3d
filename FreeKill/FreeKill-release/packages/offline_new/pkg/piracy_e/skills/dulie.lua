local dulie = fk.CreateSkill{
  name = "ofl_ex2__dulie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_ex2__dulie"] = "笃烈",
  [":ofl_ex2__dulie"] = "锁定技，当你拼点后，你令本次拼点没赢的角色将手牌补至体力上限（至多为五）。",
}

dulie:addEffect(fk.PindianResultConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dulie.name) and (data.from == player or data.to == player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if (data.from == p or data.to == p) and data.winner ~= p and
        not p.dead and p:getHandcardNum() < math.min(5, p.maxHp) then
        p:drawCards(math.min(5, p.maxHp) - p:getHandcardNum(), dulie.name)
      end
    end
  end
})

return dulie
