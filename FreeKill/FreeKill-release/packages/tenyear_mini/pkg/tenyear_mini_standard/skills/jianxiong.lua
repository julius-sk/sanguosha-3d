
local jianxiong = fk.CreateSkill{
  name = "ty_m__jianxiong",
}

Fk:loadTranslationTable{
  ["ty_m__jianxiong"] = "奸雄",
  [":ty_m__jianxiong"] = "当你受到伤害后，你可以摸一张牌，并获得造成此伤害的牌。"..
  "若此牌是【杀】且你的体力值小于伤害来源，你可以对其使用此【杀】；若不是牌造成的伤害，则改为摸两张牌。",

  ["#ty_m__jianxiong-use"] = "奸雄：你可以对 %dest 使用此【杀】",

  ["$ty_m__jianxiong1"] = "",
  ["$ty_m__jianxiong2"] = "",
}

jianxiong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.card then
      player:drawCards(1, jianxiong.name)
      if room:getCardArea(data.card) == Card.Processing then
        room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, jianxiong.name)
        if player.dead then return end
        if data.from and player.hp < data.from.hp and
          #Card:getIdList(data.card) == 1 then
          local id = Card:getIdList(data.card)[1]
          if table.contains(player:getCardIds("h"), id) and Fk:getCardById(id).trueName == "slash" then
            room:askToUseRealCard(player, {
              pattern = { id },
              skill_name = jianxiong.name,
              prompt = "#ty_m__jianxiong-use::"..data.from.id,
              cancelable = true,
              extra_data = {
                bypass_times = true,
                extraUse = true,
                exclusive_targets = { data.from.id },
              },
            })
          end
        end
      end
    else
      player:drawCards(2, jianxiong.name)
    end
  end,
})

return jianxiong
