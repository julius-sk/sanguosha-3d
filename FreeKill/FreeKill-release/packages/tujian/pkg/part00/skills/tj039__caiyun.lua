-- General: 魏蔡文姬 (tj039__weicaiwenji)
-- Skill: 才韵 (tj039__caiyun)
-- original
local caiyun = fk.CreateSkill{
  name = "tj039__caiyun",
}

Fk:loadTranslationTable{
  ["tj039__caiyun"] = "才韵",
  [":tj039__caiyun"] = "你使用一张牌时:1. 若此牌与你使用的上一张牌非同名且押韵，你可以摸三张牌并弃置一张牌，然后本回合手牌上限+1; 2.若此牌与你使用的上一张牌同名，你可以摸三张牌并弃置两张牌。",

  ["#tj039__caiyun-rhyme"] = "才韵：此牌与上一张牌押韵，你可以摸三张牌并弃置一张牌，本回合手牌上限+1",
  ["#tj039__caiyun-same"] = "才韵：此牌与上一张牌同名，你可以摸三张牌并弃置两张牌",
}

-- 押韵分组：按用户《三国杀身份场新概念介绍v5》的「押韵表」（按牌名尾字韵母分组）。
-- 键是牌的 trueName。表里没有的牌永不押韵。
-- 标 [补] 的是押韵表以外、我按同样的韵母规则补的牌。
local rhymes = {
  -- a / ia
  slash = "a", archery_attack = "a", vine = "a", wooden_ox = "a",
  bogus_flower = "a", -- [补] 树上开花
  -- i
  god_salvation = "i", nullification = "i", halberd = "i", unexpectation = "i", foresight = "i",
  silver_lion = "i", known_both = "i",
  -- u
  indulgence = "u", chitu = "u", dilu = "u", crossbow = "u", axe = "u",
  graft_flower = "u", -- [补] 移花接木
  -- ao / iao
  peach = "ao", dismantlement = "ao", blade = "ao", spear = "ao", guding_blade = "ao", triblade = "ao",
  -- ou / iu
  ex_nihilo = "ou", duel = "ou", analeptic = "ou", hualiu = "ou",
  -- an / uan
  jink = "an", dayuan = "an", supply_shortage = "an", iron_chain = "an", five_elements_fan = "an",
  chasing_near = "an", lure_tiger = "an",
  fan = "an", -- [补] 朱雀羽扇
  -- ian
  lightning = "ian", zhuahuangfeidian = "ian", alliance_feast = "ian", double_swords = "ian",
  qinggang_sword = "ian", yitian_sword = "ian",
  ice_sword = "ian", -- [补] 寒冰剑
  -- en / un / eng
  amazing_grace = "en", collateral = "en", eight_diagram = "en", nioh_shield = "en", drowning = "en",
  -- in / ing
  savage_assault = "in", zixing = "in", jueying = "in", breastplate = "in",
  -- ang
  snatch = "ang",
  crossing_the_river_in_white = "ang", -- [补] 白衣渡江
  -- ong
  fire_attack = "ong",
  kylin_bow = "ong", -- [补] 麒麟弓
  -- ui / ai
  dark_armor = "ai",
}

--- 0 = nothing, 1 = rhymes (different name), 2 = same name
local function caiyunState(player, data)
  local room = player.room
  local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  if not use_event then return 0 end
  local last
  room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
    if e.id < use_event.id and e.data.from == player then
      last = e.data.card
      return true
    end
  end, 0)
  if not last then return 0 end
  if last.trueName == data.card.trueName then return 2 end
  local r1, r2 = rhymes[last.trueName], rhymes[data.card.trueName]
  if r1 and r1 == r2 then return 1 end
  return 0
end

caiyun:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(caiyun.name) and caiyunState(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local state = caiyunState(player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = caiyun.name,
      prompt = state == 2 and "#tj039__caiyun-same" or "#tj039__caiyun-rhyme",
    }) then
      event:setCostData(self, {choice = state})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local state = event:getCostData(self).choice
    player:drawCards(3, caiyun.name)
    if player.dead then return end
    local n = state == 2 and 2 or 1
    room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = caiyun.name,
      cancelable = false,
    })
    if state == 1 and not player.dead then
      room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 1)
    end
  end,
})

-- AI：摸三弃一/弃二，净赚牌，总是发动
caiyun:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return caiyun
