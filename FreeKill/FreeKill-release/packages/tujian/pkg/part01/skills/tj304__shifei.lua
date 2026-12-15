-- General: tj304__mouguotufengji (谋郭图逢纪)  Skill: tj304__shifei (饰非)
-- adapted from yj/pkg/yj2015/skills/shifei.lua (GPL-3.0)
local tj304__shifei = fk.CreateSkill {
  name = "tj304__shifei",
}

Fk:loadTranslationTable{
  ["tj304__shifei"] = "饰非",
  [":tj304__shifei"] = "当你需要使用或打出【闪】时，你可以令当前回合角色摸一张牌。若其手牌数不为全场唯一最多，你弃置手牌数最多的一名角色一张牌，视为使用或打出一张【闪】",

  ["#tj304__shifei"] = "饰非：令 %dest 摸一张牌，然后弃置手牌唯一最多角色的一张牌，视为使用或打出【闪】",
  ["#tj304__shifei-choose"] = "饰非：弃置全场手牌最多的一名角色的一张牌",
}

tj304__shifei:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "jink",
  prompt = function(self, player)
    return "#tj304__shifei::"..Fk:currentRoom().current.id
  end,
  card_num = 0,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local c = Fk:cloneCard("jink")
    c.skillName = tj304__shifei.name
    return c
  end,
  before_use = function(self, player)
    local room = player.room
    room.current:drawCards(1, tj304__shifei.name)
    if not player.dead then
      local targets = table.filter(room.alive_players, function (p)
        return table.every(room.alive_players, function (q)
          return p:getHandcardNum() >= q:getHandcardNum()
        end)
      end)
      if #targets == 1 and targets[1] == room.current then
        return tj304__shifei.name
      else
        if table.contains(targets, player) and
          not table.find(player:getCardIds("he"), function (id)
            return not player:prohibitDiscard(id)
          end) then
          table.removeOne(targets, player)
        end
        if #targets == 0 then
          return tj304__shifei.name
        end
        local to = room:askToChoosePlayers(player, {
          skill_name = tj304__shifei.name,
          min_num = 1,
          max_num = 1,
          prompt = "#tj304__shifei-choose",
          targets = targets,
          cancelable = false,
        })[1]
        if to == player then
          room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = tj304__shifei.name,
            cancelable = false,
          })
        else
          local id = room:askToChooseCard(player, {
            target = to,
            flag = "he",
            skill_name = tj304__shifei.name,
          })
          room:throwCard(id, tj304__shifei.name, to, player)
        end
      end
    end
  end,
  enabled_at_response = function (self, player)
    return not Fk:currentRoom().current.dead
  end,
})

-- AI: answer jink requests (use or play out); decline everything else. Discard target inside before_use below.
tj304__shifei:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local pattern = ai.data[2]
    if (ai.command == "AskForUseCard" or ai.command == "AskForResponseCard") and type(pattern) == "string" and
      pattern:find("jink") then
      return { {}, {} }, 1
    end
    return false
  end,
})
-- discard from an enemy among the largest hands (myself only when forced)
tj304__shifei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local pick = table.find(targets, function(p) return ai:isEnemy(p) end) or
      table.find(targets, function(p) return p ~= ai.player and not ai:isFriend(p) end) or
      table.find(targets, function(p) return p == ai.player end) or targets[1]
    return { pick }, 1
  end,
})

return tj304__shifei
