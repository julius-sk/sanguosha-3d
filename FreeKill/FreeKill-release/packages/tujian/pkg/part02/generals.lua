-- tujian part02: generals. Returns a function(extension).
-- Skills that are only granted by another skill (系力 via 战缘, 立世 via 降祸, 承奉/统荫 via 匡祚,
-- 短兵/英姿/荡尘/奋威 via 绮胄) are not innate; they are linked through the granting skill's `related_skills`.
-- Requires the "utility" package (private marks, premeditate, family skills).
return function(extension)
  do
    local general = General:new(extension, "tj236__panjun", "wu", 3, 3)
    general:addSkills { "tj236__guanwei", "tj236__gongqing" }
  end
  do
    local general = General:new(extension, "tj056__wangyuanji", "wei", 3, 3, General.Female)
    general:addSkills { "tj056__shiren", "tj056__fuluan" }
  end
  do
    local general = General:new(extension, "tj116__feiyi", "shu", 4, 4)
    general:addSkills { "tj116__yanru", "tj116__hezhong" }
  end
  do
    local general = General:new(extension, "tj163__zongyu", "shu", 4, 4)
    general:addSkills { "tj163__qiao", "tj163__chengshang" }
  end
  do
    local general = General:new(extension, "tj266__sunchen", "wu", 5, 5)
    general:addSkills { "tj266__zigu", "tj266__zuowei" }
  end
  do
    local general = General:new(extension, "tj087__xuwen", "wei", 4, 4, General.Female)
    general:addSkills { "tj087__fuhui", "tj087__mohua" }
  end
  do
    local general = General:new(extension, "tj099__jieguanyu", "shu", 5, 5)
    general:addSkills { "tj099__nianen", "tj099__tuodao", "tj099__guanjue" }
  end
  do
    local general = General:new(extension, "tj345__dongwan", "qun", 4, 4, General.Female)
    general:addSkills { "tj345__shengdu", "tj345__jieling" }
  end
  do
    local general = General:new(extension, "tj214__wuguotai", "wu", 3, 3, General.Female)
    general:addSkills { "tj214__ganlu", "tj214__buyi" }
  end
  do
    local general = General:new(extension, "tj281__moupangde", "qun", 4, 4)
    general:addSkills { "tj281__mengjin", "tj281__xiaoxi" }
  end
  do
    local general = General:new(extension, "tj213__moulingtong", "wu", 4, 4)
    general:addSkills { "tj213__xuanfeng", "tj213__yongjin" }
  end
  do
    local general = General:new(extension, "tj127__mouliaohua", "shu", 4, 5)
    general:addSkills { "tj127__dangxian", "tj127__fuli" }
  end
  do
    local general = General:new(extension, "tj075__mouhulie", "wei", 5, 5)
    general:addSkills { "tj075__chuanyu", "tj075__yitou" }
  end
  do
    local general = General:new(extension, "tj358__liuhui", "qun", 3, 3)
    general:addSkills { "tj358__geyuan", "tj358__jieshu", "tj358__zhongcha" }
  end
  do
    local general = General:new(extension, "tj037__mouchengyu", "wei", 3, 3)
    general:addSkills { "tj037__shizha", "tj037__gaojian" }
  end
  do
    local general = General:new(extension, "tj294__mouzhangren", "qun", 5, 5)
    general:addSkills { "tj294__shedao", "tj294__xunshi", "tj294__zhengong" }
  end
  do
    local general = General:new(extension, "tj268__linglie", "wu", 4, 4)
    general:addSkills { "tj268__shouhu", "tj268__ningzhun" }
  end
  do
    local general = General:new(extension, "tj014__jiexunyu", "wei", 3, 3)
    general:addSkills { "tj014__quhu", "tj014__jieming", "tj014__kuangzuo" }
  end
  do
    local general = General:new(extension, "tj187__jielvmeng", "wu", 4, 4)
    general:addSkills { "tj187__shelie", "tj187__botu", "tj187__gongxin" }
  end
  do
    local general = General:new(extension, "tj129__moujianyongsunqian", "shu", 4, 4)
    general:addSkills { "tj129__qiaozong", "tj129__yashuo" }
  end
  do
    local general = General:new(extension, "tj282__jiezuoci", "qun", 3, 3)
    general:addSkills { "tj282__huashen", "tj282__xinsheng", "tj282__xianren" }
  end
  do
    local general = General:new(extension, "tj286__weimateng", "qun", 4, 4)
    general:addSkills { "tj286__heqi", "tj286__huirui", "tj286__xiaoben" }
  end
  do
    local general = General:new(extension, "tj121__moumasu", "shu", 4, 4)
    general:addSkills { "tj121__chengce", "tj121__xinzhan" }
  end
  do
    local general = General:new(extension, "tj233__zhouchu", "wu", 1, 4)
    general.shield = 4
    general:addSkills { "tj233__xianghai", "tj233__chuhai", "tj233__yilie" }
  end
  do
    local general = General:new(extension, "tj288__lezoushi", "qun", 3, 3, General.Female)
    general:addSkills { "tj288__yunzheng", "tj288__huoxin", "tj288__huoshui" }
  end
  do
    local general = General:new(extension, "tj199__mousunjian", "wu", 3, 5)
    general.shield = 1
    general:addSkills { "tj199__yinglie", "tj199__zhanxiong", "tj199__polu" }
  end
  do
    local general = General:new(extension, "tj251__sunhanhua", "wu", 3, 3, General.Female)
    general:addSkills { "tj251__chongxu", "tj251__huiling", "tj251__taji" }
  end
  do
    local general = General:new(extension, "tj135__mouliuchen", "shu", 4, 4)
    general:addSkills { "tj135__zhanjue", "tj135__jujiang", "tj135__qinwang" }
  end
  do
    local general = General:new(extension, "tj015__mouxunyu", "wei", 3, 3)
    general:addSkills { "tj015__bizuo", "tj015__shimou" }
  end
  do
    local general = General:new(extension, "tj151__huaman", "shu", 4, 4, General.Female)
    general:addSkills { "tj151__manyi", "tj151__mansi", "tj151__souying", "tj151__zhanyuan" }
  end
  do
    local general = General:new(extension, "tj235__heqi", "wu", 4, 4)
    general:addSkills { "tj235__rongjia", "tj235__qizhou" }
  end
  do
    local general = General:new(extension, "tj102__wuzhugeliang", "shu", 4, 7)
    general:addSkills { "tj102__jincui", "tj102__qingshi", "tj102__zhizhe" }
  end
  do
    local general = General:new(extension, "tj052__wenyang", "wei", 5, 5)
    general.subkingdom = "wu" -- 魏势力技 / 吴势力技
    general:addSkills { "tj052__quedi", "tj052__choujue", "tj052__chuifeng", "tj052__chongjian" }
  end
  do
    local general = General:new(extension, "tj026__zuzhonghui", "wei", 3, 4)
    general:addSkills { "tj026__yuzhi", "tj026__xieshu", "tj026__baozu" }
  end
  do
    local general = General:new(extension, "tj372__shenzhonghui", "shen", 4, 4)
    general:addSkills { "tj372__linjie", "tj372__duzhang", "tj372__jianghuo" }
  end

  Fk:loadTranslationTable{
    ["tj236__panjun"] = "潘濬",
    ["#tj236__panjun"] = "劈涛踏浪",
    ["designer:tj236__panjun"] = "图鉴",
    ["tj056__wangyuanji"] = "王元姬",
    ["#tj056__wangyuanji"] = "温情良缘",
    ["designer:tj056__wangyuanji"] = "图鉴",
    ["tj116__feiyi"] = "费祎",
    ["#tj116__feiyi"] = "中才之相",
    ["designer:tj116__feiyi"] = "图鉴",
    ["tj163__zongyu"] = "宗预",
    ["#tj163__zongyu"] = "威兵白帝",
    ["designer:tj163__zongyu"] = "图鉴",
    ["tj266__sunchen"] = "孙綝",
    ["#tj266__sunchen"] = "凶竖盈溢",
    ["designer:tj266__sunchen"] = "图鉴",
    ["tj087__xuwen"] = "徐妏",
    ["#tj087__xuwen"] = "锦色芳华",
    ["designer:tj087__xuwen"] = "图鉴",
    ["tj099__jieguanyu"] = "界关羽",
    ["#tj099__jieguanyu"] = "美髯公",
    ["designer:tj099__jieguanyu"] = "图鉴",
    ["tj345__dongwan"] = "董绾",
    ["#tj345__dongwan"] = "长乐未央",
    ["designer:tj345__dongwan"] = "图鉴",
    ["tj214__wuguotai"] = "吴国太",
    ["#tj214__wuguotai"] = "金秋雨露",
    ["designer:tj214__wuguotai"] = "图鉴",
    ["tj281__moupangde"] = "谋庞德",
    ["#tj281__moupangde"] = "临水一战",
    ["designer:tj281__moupangde"] = "图鉴",
    ["tj213__moulingtong"] = "谋凌统",
    ["#tj213__moulingtong"] = "乘帆破浪",
    ["designer:tj213__moulingtong"] = "图鉴",
    ["tj127__mouliaohua"] = "谋廖化",
    ["#tj127__mouliaohua"] = "白刃相接",
    ["designer:tj127__mouliaohua"] = "图鉴",
    ["tj075__mouhulie"] = "谋胡烈",
    ["#tj075__mouhulie"] = "暗舆平叛",
    ["designer:tj075__mouhulie"] = "图鉴",
    ["tj358__liuhui"] = "刘徽",
    ["#tj358__liuhui"] = "周天古率",
    ["designer:tj358__liuhui"] = "图鉴",
    ["tj037__mouchengyu"] = "谋程昱",
    ["#tj037__mouchengyu"] = "沐风知秋",
    ["designer:tj037__mouchengyu"] = "图鉴",
    ["tj294__mouzhangren"] = "谋张任",
    ["#tj294__mouzhangren"] = "尖峰致溃",
    ["designer:tj294__mouzhangren"] = "图鉴",
    ["tj268__linglie"] = "凌烈",
    ["#tj268__linglie"] = "烈虎千狩",
    ["designer:tj268__linglie"] = "图鉴",
    ["tj014__jiexunyu"] = "界荀彧",
    ["#tj014__jiexunyu"] = "战场绝版",
    ["designer:tj014__jiexunyu"] = "图鉴",
    ["tj187__jielvmeng"] = "界吕蒙",
    ["#tj187__jielvmeng"] = "携粽濯荷",
    ["designer:tj187__jielvmeng"] = "图鉴",
    ["tj129__moujianyongsunqian"] = "谋简雍孙乾",
    ["#tj129__moujianyongsunqian"] = "优说风议",
    ["designer:tj129__moujianyongsunqian"] = "图鉴",
    ["tj282__jiezuoci"] = "界左慈",
    ["#tj282__jiezuoci"] = "谜之仙人",
    ["designer:tj282__jiezuoci"] = "图鉴",
    ["tj286__weimateng"] = "威马腾",
    ["#tj286__weimateng"] = "千骑卷黄沙",
    ["designer:tj286__weimateng"] = "图鉴",
    ["tj121__moumasu"] = "谋马谡",
    ["#tj121__moumasu"] = "服心屈兵",
    ["designer:tj121__moumasu"] = "图鉴",
    ["tj233__zhouchu"] = "周处",
    ["#tj233__zhouchu"] = "翻浪搏蛟",
    ["designer:tj233__zhouchu"] = "图鉴",
    ["tj288__lezoushi"] = "乐邹氏",
    ["#tj288__lezoushi"] = "抱琴抚秋",
    ["designer:tj288__lezoushi"] = "图鉴",
    ["tj199__mousunjian"] = "谋孙坚",
    ["#tj199__mousunjian"] = "武烈开疆",
    ["designer:tj199__mousunjian"] = "图鉴",
    ["tj251__sunhanhua"] = "孙寒华",
    ["#tj251__sunhanhua"] = "威灵尽显",
    ["designer:tj251__sunhanhua"] = "图鉴",
    ["tj135__mouliuchen"] = "谋刘谌",
    ["#tj135__mouliuchen"] = "烈帝后裔",
    ["designer:tj135__mouliuchen"] = "图鉴",
    ["tj015__mouxunyu"] = "谋荀彧",
    ["#tj015__mouxunyu"] = "贞谋弼汉",
    ["designer:tj015__mouxunyu"] = "图鉴",
    ["tj151__huaman"] = "花鬘",
    ["#tj151__huaman"] = "芳踪载馨",
    ["designer:tj151__huaman"] = "图鉴",
    ["tj235__heqi"] = "贺齐",
    ["#tj235__heqi"] = "津南救援",
    ["designer:tj235__heqi"] = "图鉴",
    ["tj102__wuzhugeliang"] = "武诸葛亮",
    ["#tj102__wuzhugeliang"] = "忠武良弼",
    ["designer:tj102__wuzhugeliang"] = "图鉴",
    ["tj052__wenyang"] = "文鸯",
    ["#tj052__wenyang"] = "独骑破军",
    ["designer:tj052__wenyang"] = "图鉴",
    ["tj026__zuzhonghui"] = "族钟会",
    ["#tj026__zuzhonghui"] = "一将功成",
    ["designer:tj026__zuzhonghui"] = "图鉴",
    ["tj372__shenzhonghui"] = "神钟会",
    ["#tj372__shenzhonghui"] = "荡徊的蜚螭",
    ["designer:tj372__shenzhonghui"] = "图鉴",
  }
end
