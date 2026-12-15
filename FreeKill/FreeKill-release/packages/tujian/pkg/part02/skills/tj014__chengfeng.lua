-- General: 界荀彧 (tj014__jiexunyu) / derived skill: 承奉 (tj014__chengfeng), granted by 匡祚 (tj014__kuangzuo)
-- adapted from tenyear/pkg/tenyear_star/skills/chengfeng.lua (FreeKill community package, GPL-3.0)
local tj014__chengfeng = fk.CreateSkill {
  name = "tj014__chengfeng",
}

Fk:loadTranslationTable{
  ["tj014__chengfeng"] = "承奉",
  [":tj014__chengfeng"] = "每回合限一次，你可以将一张红色“匡祚”牌当【闪】或黑色“匡祚”牌当【无懈可击】对即将对你生效的牌使用，此牌结算后，"..
  "若“匡祚”不足两种颜色，你可以将牌堆顶一张牌置为“匡祚”。",

  ["#tj014__chengfeng"] = "承奉：你可以将红色“匡祚”当【闪】、黑色“匡祚”当【无懈可击】对即将对你生效的牌使用",
  ["#tj014__chengfeng-put"] = "承奉：是否将牌堆顶一张牌置为“匡祚”？",

}

-- 能否把这张“匡祚”当 name 用。不直接用 getViewAsCardNames：服务器端询问【无懈可击】时没有当前请求
-- （current_request_handler 为空），它会报 player.lua:1240 handler nil（games 2026-12-13）
local function canViewAs(player, name, id)
  if ClientInstance and ClientInstance.current_request_handler then
    return #player:getViewAsCardNames(tj014__chengfeng.name, {name}, {id}) > 0
  end
  if Fk.currentResponsePattern == nil then return false end
  local c = Fk:cloneCard(name)
  c.skillName = tj014__chengfeng.name
  c:addSubcard(id)
  return Exppattern:Parse(Fk.currentResponsePattern):match(c) and not player:prohibitUse(c)
end

tj014__chengfeng:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "jink,nullification",
  prompt = "#tj014__chengfeng",
  expand_pile = "tj014__kuangzuo",
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 1,
      min_num = 1,
      -- 无色“匡祚”既不能当【闪】也不能当【无懈可击】（games2 2026-12-13：曾可选中，view_as 报 card nil）
      pattern = ".|.|red,black|tj014__kuangzuo",
    }
    if card_name == "jink" then
      vs_pattern.pattern = ".|.|red|tj014__kuangzuo"
    elseif card_name == "nullification" then
      vs_pattern.pattern = ".|.|black|tj014__kuangzuo"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card
    if Fk:getCardById(cards[1]).color == Card.Red then
      card = Fk:cloneCard("jink")
    elseif Fk:getCardById(cards[1]).color == Card.Black then
      card = Fk:cloneCard("nullification")
    end
    if not card then return end
    card.skillName = tj014__chengfeng.name
    card:addSubcard(cards[1])
    return card
  end,
  after_use = function(self, player, use)
    local room = player.room
    if not player.dead then
      local colors = {}
      for _, id in ipairs(player:getPile("tj014__kuangzuo")) do
        table.insertIfNeed(colors, Fk:getCardById(id).color)
      end
      table.removeOne(colors, Card.NoColor)
      if #colors < 2 and room:askToSkillInvoke(player, {
        skill_name = tj014__chengfeng.name,
        prompt = "#tj014__chengfeng-put",
      }) then
        player:addToPile("tj014__kuangzuo", room:getNCards(1), true, tj014__chengfeng.name, player)
      end
    end
  end,
  enabled_at_response = function(self, player, response)
    if not response and player:usedSkillTimes(tj014__chengfeng.name, Player.HistoryTurn) == 0 then
      for _, id in ipairs(player:getPile("tj014__kuangzuo")) do
        if Fk:getCardById(id).color == Card.Red and canViewAs(player, "jink", id) then
          return true
        end
        if Fk:getCardById(id).color == Card.Black and canViewAs(player, "nullification", id)
          and player:getMark("tj014__chengfeng_activated") ~= 0 then
          return true
        end
      end
    end
  end,
  enabled_at_nullification = function (self, player, data)
    return data and data.to == player and player:usedSkillTimes(tj014__chengfeng.name, Player.HistoryTurn) == 0 and
      table.find(player:getPile("tj014__kuangzuo"), function (id)
        return Fk:getCardById(id).color == Card.Black
      end) ~= nil
  end,
})

tj014__chengfeng:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    if data.afterRequest and (data.extra_data or {}).tj014__chengfeng_effected then
      return player:getMark("tj014__chengfeng_activated") ~= 0
    end

    return
      player:hasSkill(tj014__chengfeng.name) and
      data.eventData and
      data.eventData.to == player and
      Exppattern:Parse(data.pattern):match(Fk:cloneCard("nullification"))
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.afterRequest then
      room:setPlayerMark(player, "tj014__chengfeng_activated", 0)
    else
      room:setPlayerMark(player, "tj014__chengfeng_activated", 1)
      data.extra_data = data.extra_data or {}
      data.extra_data.tj014__chengfeng_effected = true
    end
  end,
})

-- AI: 当【闪】/【无懈可击】由引擎的转化技响应补丁处理；结算后补“匡祚”是纯收益
tj014__chengfeng:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj014__chengfeng
