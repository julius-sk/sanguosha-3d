-- 界马谡「心战」的效果，供心战本体和「制蛮」（成为【南蛮入侵】目标时发动一次心战）共用。
-- 观看牌堆顶的写法 adapted from yj/pkg/yj2011/skills/xinzhan.lua (FreeKill community package, GPL-3.0)
-- 判断（待用户确认）：
--   * 先选一种花色，再从这五张里选该花色的任意张（至少一张）展示并获得；也可以一张都不拿；
--   * 「将其余任意数量的牌与另一名角色随机等量的手牌交换并置于牌堆顶」：你从剩下的牌里选 k 张（k 不超过其手牌数）交给一名其他角色，
--     其随机 k 张手牌置于牌堆顶；没被交换的牌按原顺序放回牌堆顶，换来的手牌放在它们上面。
local X = {}
X.NAME = "tj120__xinzhan"

Fk:loadTranslationTable{
  ["#tj120__xinzhan-suit"] = "心战：选择一种花色，展示并获得其中该花色的任意张牌",
  ["#tj120__xinzhan-get"] = "心战：选择要展示并获得的%arg牌",
  ["#tj120__xinzhan-swap"] = "心战：你可以选择一名其他角色，用剩余的牌与其随机等量的手牌交换（其手牌置于牌堆顶）",
  ["#tj120__xinzhan-give"] = "心战：选择交给 %dest 的牌（至多%arg张）",
  ["tj120__xinzhan_view"] = "牌堆顶",
}

---@param player ServerPlayer
function X.resolve(player)
  local room = player.room
  local cards = room:getNCards(5)
  room:moveCardTo(cards, Card.Processing, nil, fk.ReasonPut, X.NAME, nil, false, player, nil, player)
  local rest = table.simpleClone(cards)
  -- 1. 展示并获得一种花色的任意张
  local suits = {}
  for _, id in ipairs(cards) do
    local s = Fk:getCardById(id):getSuitString(true)
    if s ~= "log_nosuit" then table.insertIfNeed(suits, s) end
  end
  if #suits > 0 then
    local suit = room:askToChoice(player, {
      choices = suits,
      skill_name = X.NAME,
      prompt = "#tj120__xinzhan-suit",
      cancelable = true,
    })
    if suit ~= "Cancel" then
      local of = table.filter(cards, function(id) return Fk:getCardById(id):getSuitString(true) == suit end)
      local get = room:askToChooseCards(player, {
        target = player,
        min = 1,
        max = #of,
        flag = { card_data = { { "tj120__xinzhan_view", of } } },
        skill_name = X.NAME,
        prompt = "#tj120__xinzhan-get:::" .. suit,
        cancelable = false,
      })
      if #get > 0 then
        room:showCards(get, player)
        for _, id in ipairs(get) do table.removeOne(rest, id) end
        room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonJustMove, X.NAME, nil, true, player)
      end
    end
  end
  -- 2. 剩余的牌与另一名角色随机等量手牌交换
  local swapIn = {}
  if #rest > 0 and not player.dead then
    local targets = table.filter(player.room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end)
    if #targets > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        skill_name = X.NAME,
        prompt = "#tj120__xinzhan-swap",
        cancelable = true,
      })[1]
      if to then
        local max = math.min(#rest, to:getHandcardNum())
        local give = room:askToChooseCards(player, {
          target = to,
          min = 1,
          max = max,
          flag = { card_data = { { "tj120__xinzhan_view", rest } } },
          skill_name = X.NAME,
          prompt = "#tj120__xinzhan-give::" .. to.id .. ":" .. max,
          cancelable = false,
        })
        if #give > 0 then
          swapIn = table.random(to:getCardIds("h"), #give)
          for _, id in ipairs(give) do table.removeOne(rest, id) end
          room:moveCards({
            ids = give,
            to = to,
            toArea = Card.PlayerHand,
            moveReason = fk.ReasonGive,
            proposer = player,
            skillName = X.NAME,
            moveVisible = false,
          })
        end
      end
    end
  end
  if #rest > 0 then
    room:returnCardsToDrawPile(player, rest, X.NAME, "top", false)
  end
  if #swapIn > 0 then
    local owner = room:getCardOwner(swapIn[1])
    room:moveCards({
      ids = swapIn,
      from = owner,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonPut,
      proposer = player,
      skillName = X.NAME,
      moveVisible = false,
      drawPilePosition = 1,
    })
  end
end

return X
