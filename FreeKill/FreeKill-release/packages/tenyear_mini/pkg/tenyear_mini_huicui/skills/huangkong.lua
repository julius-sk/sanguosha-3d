
local huangkong = fk.CreateSkill {
  name = "ty_m__huangkong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__huangkong"] = "惶恐",
  [":ty_m__huangkong"] = "锁定技，你的回合外，当你成为【杀】或普通锦囊牌的目标后，若你手牌数小于等于体力值，你摸一张牌。",

  ["$ty_m__huangkong1"] = "",
  ["$ty_m__huangkong2"] = "",
}

huangkong:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huangkong.name) and
      player:getHandcardNum() <= player.hp and player.room.current ~= player and
      (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, huangkong.name)
  end,
})

return huangkong
