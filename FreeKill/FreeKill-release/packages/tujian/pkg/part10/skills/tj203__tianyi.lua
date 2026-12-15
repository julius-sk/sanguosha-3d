-- General: 谋太史慈 (tj203__moutaishici) / Skill: 天义 (tj203__tianyi)
-- original
-- 取舍：
--   * 「猜测拼点结果」猜两种之一：你赢 / 你没赢（平局算没赢），拼点前由你公开猜。
--   * 猜对后「你或者体力值变化的角色」里只能选手牌数少于体力上限的；选一名，其摸牌至体力上限。
--   * 「下次受到伤害时回复一点体力」按字面用「受到伤害时」（伤害结算前）的时机，只生效一次；重复获得不叠加。
local tianyi = fk.CreateSkill {
  name = "tj203__tianyi",
}

Fk:loadTranslationTable{
  ["tj203__tianyi"] = "天义",
  [":tj203__tianyi"] = "每轮限两次，当场上角色的体力值发生变化时，你可以选择与一名其他角色拼点并猜测拼点结果：若你猜对，你可以将你或者体力值变化的角色的手牌数摸至体力上限，然后因此摸牌的角色下次受到伤害时回复一点体力。",

  ["#tj203__tianyi-choose"] = "天义：%dest 的体力值变化了，你可以与一名其他角色拼点并猜测结果",
  ["#tj203__tianyi-guess"] = "天义：猜测你与 %dest 拼点的结果",
  ["tj203__tianyi_win"] = "我赢",
  ["tj203__tianyi_notwin"] = "我没赢",
  ["#tj203__tianyi-draw"] = "天义：猜对了！你可以令其中一名角色将手牌摸至体力上限",
  ["#tj203__tianyi_guess"] = "%from 猜测拼点结果：%arg",
  ["@@tj203__tianyi"] = "天义",
}

tianyi:addEffect(fk.HpChanged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tianyi.name) and data.num ~= 0 and
      player:usedSkillTimes(tianyi.name, Player.HistoryRound) < 2 and
      table.find(player.room:getOtherPlayers(player, false), function(p) return player:canPindian(p) end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p) return player:canPindian(p) end),
      min_num = 1,
      max_num = 1,
      prompt = "#tj203__tianyi-choose::" .. target.id,
      skill_name = tianyi.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local guess = room:askToChoice(player, {
      choices = { "tj203__tianyi_win", "tj203__tianyi_notwin" },
      skill_name = tianyi.name,
      prompt = "#tj203__tianyi-guess::" .. to.id,
    })
    room:sendLog{ type = "#tj203__tianyi_guess", from = player.id, arg = guess, toast = true }
    local pindian = player:pindian({ to }, tianyi.name)
    if player.dead then return end
    local won = pindian.results[to] and pindian.results[to].winner == player
    if won ~= (guess == "tj203__tianyi_win") then return end
    local targets = {}
    for _, p in ipairs({ player, target }) do
      if not p.dead and p:getHandcardNum() < p.maxHp then
        table.insertIfNeed(targets, p)
      end
    end
    if #targets == 0 then return end
    local chosen = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj203__tianyi-draw",
      skill_name = tianyi.name,
      cancelable = true,
    })
    if #chosen == 0 then return end
    local who = chosen[1]
    local cards = who:drawCards(who.maxHp - who:getHandcardNum(), tianyi.name)
    if #cards > 0 and not who.dead then
      room:setPlayerMark(who, "@@tj203__tianyi", 1)
    end
  end,
})

-- 因此摸牌的角色下次受到伤害时回复一点体力
tianyi:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj203__tianyi") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj203__tianyi", 0)
    if player:isWounded() then
      room:recover{ who = player, num = 1, skillName = tianyi.name }
    end
  end,
})

-- AI：拼点要用掉一张牌，所以只在「猜对就能多摸 ≥ 2 张」时发动：手里有点数 ≥ 11 的牌（猜我赢），
-- 与手牌最少的敌人拼点；摸牌给缺牌最多的友方（自己或体力变化的角色）。
local function bigCard(player)
  return table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).number >= 11 end) ~= nil
end
tianyi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player = ai.player
    local prompt = ai.data[2] or ""
    if prompt:startsWith("#tj203__tianyi-draw") then
      local best
      for _, p in ipairs(ai:getEnabledTargets()) do
        if ai:isFriend(p) and (not best or p.maxHp - p:getHandcardNum() > best.maxHp - best:getHandcardNum()) then best = p end
      end
      if best then return { best }, 1 end
      return {}, 0
    end
    if not bigCard(player) then return {}, 0 end
    local hurt = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or 0)
    local gain = player.maxHp - (player:getHandcardNum() - 1)
    if hurt and ai:isFriend(hurt) then gain = math.max(gain, hurt.maxHp - hurt:getHandcardNum()) end
    if gain < 2 then return {}, 0 end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
tianyi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    return { bigCard(ai.player) and "tj203__tianyi_win" or "tj203__tianyi_notwin" }, 1
  end,
})

return tianyi
