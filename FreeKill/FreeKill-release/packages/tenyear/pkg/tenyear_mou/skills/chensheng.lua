
local chensheng = fk.CreateSkill{
  name = "chensheng",
}

Fk:loadTranslationTable{
  ["chensheng"] = "沉声",
  [":chensheng"] = "其他角色的回合结束时，若你和当前回合角色都不是手牌数唯一最多的角色，你可以摸两张牌。",

  ["$chensheng1"] = "请卿取狐狸，为天子裘。",
  ["$chensheng2"] = "朕客居许昌，唯仰丞相鼻息。",
}

chensheng:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target ~= player and player:hasSkill(chensheng.name) then
      local p = table.find(player.room.alive_players, function (p)
        return table.every(player.room.alive_players, function (q)
          return q == p or p:getHandcardNum() > q:getHandcardNum()
        end)
      end)
      return p ~= player and p ~= target
    end
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(2, chensheng.name)
  end,
})

local AI = Fk.Ltk.AI
chensheng:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return chensheng
