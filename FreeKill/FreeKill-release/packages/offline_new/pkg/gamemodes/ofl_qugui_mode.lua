-- SPDX-License-Identifier: GPL-3.0-or-later

local desc = [[
  # 驱鬼逐邪模式简介

  ---
  
  “驱鬼逐邪”是三国杀线上最经典的玩家合作PVE模式之一。最早于2014年端午期间于三国杀Online服务器开放，移动版和十周年（一将成名）服务器也多次上线此活动

  本模式是线下发行的**官方正版模式**，货号S0238，产品名《三国杀：驱鬼逐邪》。
  
  **与三服线上规则不完全相同！**

  ---

  ## 建议游戏人数

  5人。

  ---

  ## 游戏初始设置

  游戏设置时将5人分为两个阵营：鬼怪阵营（2人）和人类阵营（3人），获胜目标即为击败敌方阵营所有武将。

  ★为便于轻松游戏，在新月杀中，可以选择：由人机扮演鬼怪，也可以选择搭配副将作战。（此时鬼怪也将选取副将！）

  ---

  ## 特殊规则

  鬼怪阵营拥有特殊的复活机制：

  当某一关所有的鬼怪均阵亡后，鬼怪阵营玩家从下一关的鬼怪中随机抽取武将，然后选择其中一个，以初始游戏状态加入游戏中，如此循环，直到第四关的所有鬼怪阵亡，即为鬼怪阵营游戏失败。

  ---

  ## 游戏流程

  与三国杀基础规则相同。

  武将选取前确定座次，鬼怪阵营的一名玩家为一号位，另一名玩家为五号位。
  
  ---

  ## 关卡

  **第一关**

  先手鬼怪（随机抽取三个武将）：魑、魅、魍、魉、孟婆（3血）

  后手鬼怪（随机抽取一个武将）：秦广王、孟婆（12血）

  **第二关**

  先手鬼怪（随机抽取一个武将）：牛头、马面

  后手鬼怪（随机抽取两个武将）：楚江王、宋帝王、五官王、阎罗王（4血）

  **第三关**

  先手鬼怪（随机抽取两个武将）：黑无常、白无常、黑无常&白无常、牛头&马面

  后手鬼怪（随机抽取两个武将）：卞城王、泰山王、都市王、平等王、豹尾、鸟嘴、鱼鳃、黄蜂

  **第四关**

  先手鬼怪（随机抽取两个武将）：罗刹、夜叉、日游神&夜游神、鬼王

  后手鬼怪（随机抽取两个武将）：转轮王、地藏王、阎罗王（18血）

]]

local ofl_qugui_getLogic = function()
  ---@class LogicOflqugui: GameLogic
  local ofl_qugui_logic = GameLogic:subclass("ofl_qugui_logic")

  function ofl_qugui_logic:assignRoles()
    local room = self.room ---@type Room
    if room:getSettings("vsNPC") then
      local npc1 = room:addNpc(room.players[1], { skip_preparation = true })
      local npc2 = room:addNpc(npc1, { skip_preparation = true })
      table.removeOne(room.players, npc2)
      table.insert(room.players, npc2)
    end
    room:setCurrent(room.players[1])
    local warriors, ghosts = {}, {}
    for i = 1, #room.players do
      local p = room.players[i]
      p.role = "hidden"
      room:setPlayerProperty(p, "role_shown", false)
      room:broadcastProperty(p, "role")
      if i > 1 and i < #room.players then
        table.insert(warriors, p)
      else
        table.insert(ghosts, p)
      end
    end
    room:setBanner("ofl_qugui_warrior", warriors)
    room:setBanner("ofl_qugui_ghost", ghosts)
  end

  function ofl_qugui_logic:chooseGenerals()
    local room = self.room ---@type Room

    room:setBanner("@ofl_qugui_story", "ofl_qugui_story_1")

    local ban_list = {
      "lingju", "ol__dongzhao",
      "ofl__godjiaxu", "ofl__yingzheng", "wuzhao",
      "js__xushao", "js_re__xushao",
      "shichangshi",
      "nd_story__zhangbao", "nd_story__zhangliang",
    }
    for _, g in ipairs(ban_list) do
      table.removeOne(room.general_pile, g)
    end

    room:askToChooseIniticalGeneral(room.players[1], {
      targets = { room:getBanner("ofl_qugui_ghost")[1] },
      generals = { "qg_chi", "qg_mei", "qg_wang", "qg_liang", "mengpo" },
      needDeputy = room:getSettings("enableDeputy"),
      hideRole = true,
    })

    room:askToChooseIniticalGeneral(room.players[1], {
      targets = { room:getBanner("ofl_qugui_ghost")[2] },
      generals = { "qinguangwang", "ofl_qg__mengpo" },
      needDeputy = room:getSettings("enableDeputy"),
      hideRole = true,
    })

    room:askToChooseIniticalGeneral(room.players[1], {
      targets = room:getBanner("ofl_qugui_warrior"),
      num = room:getSettings("generalNum"),
      needDeputy = room:getSettings("enableDeputy"),
      hideRole = true,
    })
  end

  return ofl_qugui_logic
end

local function isWarrior(player)
  return table.contains(Fk:currentRoom():getBanner("ofl_qugui_warrior"), player)
end

local ofl_qugui_mode = fk.CreateGameMode{
  name = "ofl_qugui_mode",
  minPlayer = 3,
  maxPlayer = 5,
  rule = "#ofl_qugui_rule&",
  logic = ofl_qugui_getLogic,
  surrender_func = function(self, playedTime)
    local surrenderJudge = {
      { text = "time limitation: 2 min", passed = playedTime >= 120 },
      { text = "2v2: left you alive", passed = #table.filter(Fk:currentRoom().players, function(p)
      return Self:isFriend(p) and not (p.dead and p.rest == 0)
    end) < 2 and true }
    }
    return surrenderJudge
  end,
  friend_enemy_judge = function (self, targetOne, targetTwo)
    if isWarrior(targetOne) and isWarrior(targetTwo) then
      return true
    end
    if not isWarrior(targetOne) and not isWarrior(targetTwo) then
      return true
    end
    return false
  end,
  winner_getter = function(self, victim)
    if not victim.surrendered and victim.rest > 0 then
      return ""
    end

    local room = victim.room
    local alive = table.filter(room.players, function(p) ---@type Player[]
      return not p.surrendered and not (p.dead and p.rest == 0)
    end)
    local winner = isWarrior(alive[1])
    for _, p in ipairs(alive) do
      if isWarrior(p) ~= winner then
        return ""
      end
    end
    if winner then
      return room:getBanner("ofl_qugui_warrior")
    else
      return room:getBanner("ofl_qugui_ghost")
    end
  end,
}

local W = require "ui_emu.preferences"
ofl_qugui_mode.ui_settings = {
  W.PreferenceGroup {
    title = "pve_settings",

    W.SwitchRow {
      _settingsKey = "vsNPC",
      title = "m_vs_npc",
      enabled = function(settings)
        return (settings.playerNum or 0) < 4
      end,
    },
  },
}

Fk:loadTranslationTable{
  ["ofl_qugui_mode"] = "驱鬼逐邪",
  [":ofl_qugui_mode"] = desc,
  ["#ofl_qugui_rule"] = "驱鬼逐邪规则",

  ["pve_settings"] = "PVE设置",
  ["m_vs_npc"] = "人机对战",
  ["help: m_vs_npc"] = "鬼怪由人机扮演，1~3名玩家挑战人机",

  ["@ofl_qugui_story"] = "",
  ["ofl_qugui_story_1"] = "第一关",
  ["ofl_qugui_story_2"] = "第二关",
  ["ofl_qugui_story_3"] = "第三关",
  ["ofl_qugui_story_4"] = "第四关",
}

return ofl_qugui_mode
