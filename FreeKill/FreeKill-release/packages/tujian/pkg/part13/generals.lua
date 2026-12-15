-- generals of part13 (skills live in ./skills)
-- 注意：谋卢植〖司兵〗(tj321__sibing) 与王越〖试锋〗〖剑道〗(tj351__shifeng / tj351__jiandao) 的技能文件早先写在
-- pkg/part06/skills/ 里（part06 已启用、文件会被加载，但没有登记武将）。这里直接引用，不重复定义。
local U = require "packages.utility.utility"

return function(extension)
  local g
  g = General:new(extension, "tj201__mouxiaoqiao", "wu", 3, 3, General.Female)
  g:addSkills{ "tj201__tianxiang", "tj201__hongyan", "tj201__weiwan" }
  g = General:new(extension, "tj224__quancong", "wu", 4, 4)
  g:addSkills{ "tj224__yaoming", "tj224__zhenshan" }
  g = General:new(extension, "tj246__zhoufei", "wu", 3, 3, General.Female)
  g:addSkills{ "tj246__liangyuan", "tj246__lingkong", "tj246__chuchu" }
  g = General:new(extension, "tj248__xugong", "wu", 3, 3)
  g:addSkills{ "tj248__ansha", "tj248__yechou" }
  g = General:new(extension, "tj305__mouzhangrang", "qun", 3, 3)
  g:addSkills{ "tj305__luanzheng", "tj305__jiedang", "tj305__yankong" }
  g = General:new(extension, "tj321__mouluzhi", "qun", 3, 3)
  g:addSkills{ "tj321__mingren", "tj321__zhenliang", "tj321__sibing" }
  g = General:new(extension, "tj342__zuxuncai", "qun", 3, 3, General.Female)
  g:addSkills{ "tj342__lieshi", "tj342__dianzhan", "tj342__haiyin", "tj342__daojie" }
  g = General:new(extension, "tj351__wangyue", "qun", 4, 4)
  g:addSkills{ "tj351__shifeng", "tj351__jiandao" }

  -- 宗族（clan）登记：族荀采和图鉴里的荀氏武将算“颍川荀”（荀谌、荀勖的 trueName 已在官方名单里）
  for _, name in ipairs{ "zuxuncai", "jiexunyu", "mouxunyu", "mouxunyou" } do
    U.addFamilyMember(name, "yingchuan_xun")
  end

  Fk:loadTranslationTable{
    ["tj201__mouxiaoqiao"] = "谋小乔", ["#tj201__mouxiaoqiao"] = "珠玉琳琅", ["designer:tj201__mouxiaoqiao"] = "图鉴",
    ["tj224__quancong"] = "全琮", ["#tj224__quancong"] = "宵靥谜君", ["designer:tj224__quancong"] = "图鉴",
    ["tj246__zhoufei"] = "周妃", ["#tj246__zhoufei"] = "金枝玉叶", ["designer:tj246__zhoufei"] = "图鉴",
    ["tj248__xugong"] = "许贡", ["#tj248__xugong"] = "上表夺郡", ["designer:tj248__xugong"] = "图鉴",
    ["tj305__mouzhangrang"] = "谋张让", ["#tj305__mouzhangrang"] = "窃政聚敛", ["designer:tj305__mouzhangrang"] = "图鉴",
    ["tj321__mouluzhi"] = "谋卢植", ["#tj321__mouluzhi"] = "抒墨谏策", ["designer:tj321__mouluzhi"] = "图鉴",
    ["tj342__zuxuncai"] = "族荀采", ["#tj342__zuxuncai"] = "雅柔映采", ["designer:tj342__zuxuncai"] = "图鉴",
    ["tj351__wangyue"] = "王越", ["#tj351__wangyue"] = "锐通玄极", ["designer:tj351__wangyue"] = "图鉴",
  }
end
