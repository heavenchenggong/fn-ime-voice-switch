-- Hammerspoon Fn-IME-Voice-Switch
-- 按住 Fn 切到豆包语音输入，松开切回默认 IME。
-- 把 defaultInput 改成你的默认输入法 source ID。

pcall(function() hs.ipc.cliInstall() end)
pcall(function() hs.autoLaunch(true) end)

-- ▼▼▼ 改这里 ▼▼▼
local defaultInput = "com.tencent.inputmethod.wetype.pinyin"  -- 你的默认 IME
local doubaoInput  = "com.bytedance.inputmethod.doubaoime.pinyin"
-- ▲▲▲ 改这里 ▲▲▲

local previousInput = defaultInput
local fnWasDown = false

local function notify(title, text)
  hs.notify.new({
    title = title,
    informativeText = text or "",
    withdrawAfter = 1.0
  }):send()
end

local function switchInput(sourceID)
  local ok = hs.keycodes.currentSourceID(sourceID)
  if not ok then
    notify("输入法切换失败", sourceID)
  end
  return ok
end

local function isFnDown(event)
  local flags = event:getFlags()
  return flags and flags.fn == true
end

fnWatcher = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(event)
  local fnDown = isFnDown(event)
  if fnDown == fnWasDown then
    return false
  end
  fnWasDown = fnDown

  if fnDown then
    previousInput = hs.keycodes.currentSourceID() or defaultInput
    switchInput(doubaoInput)
  else
    switchInput(previousInput or defaultInput)
  end

  return false
end)

fnWatcher:start()

notify("豆包语音自动化已启用", "Fn 旁听模式：按下切豆包，松开切回")
