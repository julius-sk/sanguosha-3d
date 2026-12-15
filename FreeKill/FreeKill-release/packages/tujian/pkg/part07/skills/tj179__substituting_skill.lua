-- 陈寿「鉴古」用的衍生牌：李代桃僵（图鉴版，文字来自网站模拟器 jinnangpu.html；与引擎里随机分配手牌的 substituting 不同）
local skill = fk.CreateSkill {
  name = "tj179__substituting_skill",
}

Fk:loadTranslationTable{
  ["#tj179__substituting-give"] = "李代桃僵：交给 %src %arg张手牌",
}

skill:addEffect("cardskill", {
  prompt = "#tj179__substituting_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    -- 作为子牌的手牌使用后会离开手牌，不计入自己的手牌数
    local n = #table.filter(player:getCardIds("h"), function(id)
      return not (card and table.contains(Card:getIdList(card), id))
    end)
    return to_select ~= player and to_select:getHandcardNum() > n
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if from.dead or to.dead then return end
    local diff = to:getHandcardNum() - from:getHandcardNum()
    if diff <= 0 then return end
    local x = (diff + 1) // 2
    local cards = room:askToCards(to, {
      min_num = x, max_num = x, include_equip = false,
      skill_name = skill.name,
      prompt = "#tj179__substituting-give:" .. from.id .. "::" .. x,
      cancelable = false,
    })
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, from, fk.ReasonGive, skill.name, nil, false, to)
    end
  end,
})

return skill
