
local qiantun = fk.CreateSkill{
  name = "ofl__qiantun",
}

Fk:loadTranslationTable{
  ["ofl__qiantun"] = "谦吞",
  [":ofl__qiantun"] = "当你造成1点伤害后，你令技能数不小于你的角色摸一张牌并展示所有手牌，然后你获得其区域内一张牌。",

  ["#ofl__qiantun-prey"] = "谦吞：获得 %dest 一张牌",

  ["$ofl__qiantun1"] = "天下未定，吾当辞邑修身，何敢冒僭？",
  ["$ofl__qiantun2"] = "统摄朝野，威加海内，此皆陛下恩德！",
  ["$ofl__qiantun3"] = "满朝尽忠天子，何有不臣之人？",
  ["$ofl__qiantun4"] = "九辞封赐，足见臣一片忠心。",
}

qiantun:addEffect(fk.Damage, {
  anim_type = "drawcard",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead and #p:getSkillNameList() >= #player:getSkillNameList() then
        room:doIndicate(player, { p })
        p:drawCards(1, qiantun.name)
        if not p.dead then
          p:showCards(p:getCardIds("h"))
        end
        if not player.dead and not p:isAllNude() then
          if not (p == player and #player:getCardIds("ej") == 0) then
            local card = room:askToChooseCard(player, {
              target = p,
              flag = p == player and "ej" or "hej",
              skill_name = qiantun.name,
              prompt = "#ofl__qiantun-prey::"..p.id,
            })
            room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, qiantun.name, nil, false, player)
          end
        end
      end
    end
  end,
})

return qiantun
