-- General: 满宠 (tj031__manchong) / Skill: 御策
-- adapted from yj/pkg/yj2013/skills/yuce.lua (FreeKill community package, GPL-3.0)；猜牌部分 original
-- 判断（待用户确认）：
--   * 「若手牌数不大于体力值」指你（满宠）的手牌数与体力值；
--   * 猜测时三项各猜一个数（0 到其手牌数），伤害来源是你自己或已死亡时不能猜；
--   * 均猜对后「发动一次峻刑」：你仍需弃置一张牌，计入峻刑的发动次数 X，但不占出牌阶段三次的次数；
--     若本回合已不能选择该角色发动峻刑，则不能发动。
local J = require "packages.tujian.pkg.part12.junxing_util"

local yuce = fk.CreateSkill {
  name = "tj031__yuce",
}

Fk:loadTranslationTable{
  ["tj031__yuce"] = "御策",
  [":tj031__yuce"] = "当你受到伤害后，你可以展示一张手牌，令伤害来源选择一项：1.弃置一张与你展示的牌类别不同的手牌；2.令你回复1点体力。然后若手牌数不大于体力值，你可以猜测其手牌中与此展示的牌①花色②类别③字数相同的牌数，每猜对一项你摸一张牌，若均猜对，你可以对其发动一次“峻刑”。",

  ["#tj031__yuce-invoke"] = "御策：你可以展示一张手牌，伤害来源需弃置一张类别不同的手牌，否则你回复1点体力",
  ["#tj031__yuce-discard"] = "御策：弃置一张非%arg手牌，否则 %src 回复1点体力",
  ["#tj031__yuce-guess"] = "御策：是否猜测 %dest 手牌中与%arg花色、类别、字数相同的牌数？",
  ["#tj031__yuce-num"] = "御策：猜测 %dest 手牌中与%arg %arg2相同的牌有几张",
  ["#tj031__yuce-result"] = "%from 手牌中与展示牌%arg相同的牌数为 %arg2",
  ["#tj031__yuce-junxing"] = "御策：你可以弃置一张牌，对 %dest 发动一次“峻刑”",
}

local DIMS = { "suit", "type", "len" }

local function count(target, ref, dim)
  return #table.filter(target:getCardIds("h"), function(id)
    local c = Fk:getCardById(id)
    if dim == "suit" then return ref.suit ~= Card.NoSuit and c.suit == ref.suit end
    if dim == "type" then return c.type == ref.type end
    return c:getNameLength() == ref:getNameLength()
  end)
end

yuce:addEffect(fk.Damaged, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuce.name) and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local card = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = yuce.name,
      cancelable = true,
      prompt = "#tj031__yuce-invoke",
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local shown = Fk:getCardById(id)
    local ref = shown:clone(shown.suit, shown.number)
    player:showCards({ id })
    local from = data.from
    if player.dead or not from then return end
    local types = { "basic", "trick", "equip" }
    table.removeOne(types, ref:getTypeString())
    if from.dead or #room:askToDiscard(from, {
        skill_name = yuce.name,
        include_equip = false,
        min_num = 1,
        max_num = 1,
        pattern = ".|.|.|hand|.|" .. table.concat(types, ","),
        prompt = "#tj031__yuce-discard:" .. player.id .. "::" .. ref:getTypeString(),
        cancelable = true,
      }) == 0 then
      if player:isWounded() then
        room:recover{ who = player, num = 1, recoverBy = player, skillName = yuce.name }
      end
    end
    -- 猜牌
    if player.dead or from.dead or from == player then return end
    if player:getHandcardNum() > player.hp then return end
    if not room:askToSkillInvoke(player, {
        skill_name = yuce.name,
        prompt = "#tj031__yuce-guess::" .. from.id .. ":" .. ref:toLogString(),
      }) then
      return
    end
    local n = from:getHandcardNum()
    local nums = {}
    for i = 0, n do table.insert(nums, tostring(i)) end
    local right = 0
    for _, dim in ipairs(DIMS) do
      local guess = room:askToChoice(player, {
        choices = table.simpleClone(nums),
        skill_name = yuce.name,
        prompt = "#tj031__yuce-num::" .. from.id .. ":" .. ref:toLogString() .. ":" .. "tj031__junxing_crit_" .. dim,
      })
      local real = count(from, ref, dim)
      room:sendLog{
        type = "#tj031__yuce-result",
        from = from.id,
        arg = "tj031__junxing_crit_" .. dim,
        arg2 = tostring(real),
      }
      if tonumber(guess) == real then right = right + 1 end
    end
    if right > 0 then
      player:drawCards(right, yuce.name)
    end
    if right == #DIMS and not player.dead and not from.dead and not player:isNude() and not J.banned(player, from) then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = yuce.name,
        cancelable = true,
        prompt = "#tj031__yuce-junxing::" .. from.id,
      })
      if #card > 0 then
        room:notifySkillInvoked(player, J.NAME, "control")
        J.resolve(player, from, card[1])
      end
    end
  end,
})

-- AI：受伤总展示一张牌（优先基本牌，对方较难弃不同类别的牌）；伤害来源是敌人且满宠受伤时才弃牌阻止回血；
-- 猜数按期望（花色约 1/4、类别约 2/5、字数约 1/3）；全猜对后只对敌人峻刑。
local U12 = require "packages.tujian.pkg.part12.p12_util"
yuce:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    if prompt:startsWith("#tj031__yuce-junxing") then
      local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
      cards = table.filter(cards, function(id) return Fk:getCardById(id).trueName ~= "peach" end)
      if not (to and ai:isEnemy(to)) or #cards == 0 then return {}, 0 end
      return U12.aiCheapest(ai, cards, 1), 1
    end
    local basic = table.filter(cards, function(id) return Fk:getCardById(id).type == Card.TypeBasic end)
    return U12.aiCheapest(ai, #basic > 0 and basic or cards, 1), 1
  end,
})
yuce:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local who = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2]) or -1)
    local cards = ai:getEnabledCards()
    if not who or not ai:isEnemy(who) or not who:isWounded() or #cards == 0 then return {}, 0 end
    return U12.aiCheapest(ai, cards, 1), 1
  end,
})
yuce:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
yuce:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, prompt = ai.data[1], ai.data[6] or ""
    local n = #choices - 1
    local k = prompt:endsWith("suit") and 0.25 or prompt:endsWith("type") and 0.4 or 0.33
    local g = tostring(math.floor(n * k + 0.5))
    return { table.contains(choices, g) and g or choices[1] }, 1
  end,
})

return yuce
