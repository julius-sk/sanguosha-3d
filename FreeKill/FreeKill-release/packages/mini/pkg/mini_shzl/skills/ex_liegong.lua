local liegong = fk.CreateSkill {
  name = "mini_ex__liegong",
}

Fk:loadTranslationTable{
  ["mini_ex__liegong"] = "烈弓",
  [":mini_ex__liegong"] = "①你对至其距离不大于此【杀】点数的角色使用【杀】无距离限制。②当你使用【杀】指定一个目标后：若其手牌数不大于你，"..
  "你可以令此【杀】不能被其抵消；若其体力值不小于你，你可以令此【杀】对其伤害值基数+1。若均满足，令其本回合非锁定技失效。",

  ["#mini_ex__liegong-invoke"] = "烈弓：是否对 %dest 发动“烈弓”？",
  ["@@mini_ex__liegong-turn"] = "烈弓",
  ["mini_ex__liegong_can1"] = "不能抵消",
  ["mini_ex__liegong_can2"] = "加伤",
  ["mini_ex__liegong_can_all"] = "均满足",

  ["$mini_ex__liegong1"] = "看是你快，还是我的箭快！",
  ["$mini_ex__liegong2"] = "老夫箭下，插翅难逃！",
}

liegong:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(liegong.name) and
      data.card.trueName == "slash" and
      (data.to:getHandcardNum() <= player:getHandcardNum() or data.to.hp >= player.hp)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = liegong.name,
      prompt = "#mini_ex__liegong-invoke::"..data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = data.to
    local first_effect = to:getHandcardNum() <= player:getHandcardNum()
    local second_effect = to.hp >= player.hp
    if first_effect then
      data:setDisresponsive(to)
    end
    if second_effect then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if first_effect and second_effect then
      player.room:addPlayerMark(to, "@@mini_ex__liegong-turn")
      player.room:addPlayerMark(to, MarkEnum.UncompulsoryInvalidity .. "-turn")
    end
  end,
})

liegong:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, target)
    if card and card.trueName == "slash" and player:hasSkill(liegong.name) then
      local x = player:distanceTo(target)
      if x > 0 and x < 14 then
        return card:matchVSPattern(".|" .. tostring(x) .. "~13")
      end
    end
  end,
  -- 烈弓提示
  target_tip_func = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if card.trueName == "slash" and player:hasSkill(liegong.name) and selectable then
      local ret = {}
      if (to_select:getHandcardNum() <= player:getHandcardNum()) then
        table.insert(ret, { content = "mini_ex__liegong_can1", type = "normal" })
      end
      if (to_select.hp >= player.hp) then
        table.insert(ret, { content = "mini_ex__liegong_can2", type = "normal" })
      end
      if #ret > 1 then
        return {{ content = "mini_ex__liegong_can_all", type = "normal" }}
      end
      return ret
    end
  end,
})

return liegong
