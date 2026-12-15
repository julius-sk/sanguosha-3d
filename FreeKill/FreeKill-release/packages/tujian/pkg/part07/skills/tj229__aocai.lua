-- General: 诸葛恪 (tj229__zhugeke) / Skill: 傲才 (tj229__aocai)
-- adapted from ol/pkg/xinghe/skills/aocai.lua (FreeKill community package, GPL-3.0)
local aocai = fk.CreateSkill{
  name = "tj229__aocai",
}

-- 响应时机可用的牌名。不直接用 getViewAsCardNames：服务器端询问【无懈可击】时没有当前请求（current_request_handler 为空），它会报错
local function respNames(player, skill_name, all_names, ban)
  if ClientInstance and ClientInstance.current_request_handler then
    return player:getViewAsCardNames(skill_name, all_names, nil, ban)
  end
  if Fk.currentResponsePattern == nil then return {} end
  local exp = Exppattern:Parse(Fk.currentResponsePattern)
  return table.filter(all_names, function(name)
    if ban and table.contains(ban, name) then return false end
    local c = Fk:cloneCard(name)
    c.skillName = skill_name
    return exp:match(c) and not player:prohibitUse(c)
  end)
end

Fk:loadTranslationTable{
  ["tj229__aocai"] = "傲才",
  [":tj229__aocai"] = "你的回合外，当你需要使用或打出一张基本牌时，你可以观看牌堆顶四张牌，然后你可以使用或打出其中一张此牌名的牌，该牌相关的所有结算完毕后，你可以观看牌堆顶的两张牌且使用其中一张牌然后可以将其余牌置于牌堆底。",

  ["#tj229__aocai-use"] = "傲才：你可以使用牌堆顶两张牌中的一张",
  ["#tj229__aocai-bottom"] = "傲才：是否将这些牌置于牌堆底？",
  ["tj229__aocai_bottom"] = "置于牌堆底",
  ["#tj229__aocai"] = "傲才：你可以使用或打出其中你需要的基本牌",

}

aocai:addEffect("viewas", {
  anim_type = "special",
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj229__aocai",
  expand_pile = function(self, player)
    local n = 4
    local ids = {}
    for i = 1, n, 1 do
      if i > #Fk:currentRoom().draw_pile then break end
      table.insert(ids, Fk:currentRoom().draw_pile[i])
    end
    return ids
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 and table.contains(Fk:currentRoom().draw_pile, to_select) then
      local card = Fk:getCardById(to_select)
      if card.type == Card.TypeBasic then
        if Fk.currentResponsePattern == nil then
          return player:canUse(card) and not player:prohibitUse(card)
        else
          return Exppattern:Parse(Fk.currentResponsePattern):match(card)
        end
      end
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:getCardById(cards[1])
  end,
  enabled_at_play = Util.FalseFunc,
  after_use = function(self, player, use)
    if player.dead then return end
    local room = player.room
    local ids = {}
    for i = 1, 2 do
      if room.draw_pile[i] then
        table.insert(ids, room.draw_pile[i])
      end
    end
    if #ids == 0 then return end
    room:askToUseRealCard(player, {
      pattern = ids,
      expand_pile = ids,
      skill_name = aocai.name,
      prompt = "#tj229__aocai-use",
      extra_data = { bypass_times = true, extraUse = true },
      cancelable = true,
    })
    if player.dead then return end
    local rest = table.filter(ids, function(id)
      return table.contains(room.draw_pile, id)
    end)
    if #rest == 0 then return end
    local choice = room:askToViewCardsAndChoice(player, {
      cards = rest,
      choices = { "tj229__aocai_bottom", "Cancel" },
      skill_name = aocai.name,
      prompt = "#tj229__aocai-bottom",
    })
    if choice == "tj229__aocai_bottom" then
      room:moveCards{
        ids = rest,
        toArea = Card.DrawPile,
        moveReason = fk.ReasonPut,
        skillName = aocai.name,
        proposer = player,
        drawPilePosition = -1,
        moveVisible = false,
      }
    end
  end,
  enabled_at_response = function(self, player, response)
    return Fk:currentRoom().current ~= player and
      #respNames(player, aocai.name, Fk:getAllCardNames("b")) > 0
  end,
})

-- AI (batch3): out of turn, answer basic-card requests with a matching card from the top four.
aocai:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "PlayCard" then return nil end
    local ids = ai:getEnabledCards()
    if #ids == 0 then return nil end
    return { { ids[1] }, {} }, 1
  end,
})

return aocai
