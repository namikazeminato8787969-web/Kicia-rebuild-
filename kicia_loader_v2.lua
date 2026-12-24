local url = "https://raw.githubusercontent.com/namikazeminato8787969-web/Kicia-rebuild-/main/Fixed%20Kiciahook.lua"
url = url .. "?nocache=" .. tostring(math.floor(tick() * 1000))
local src = game:HttpGet(url)
assert(type(src) == "string" and #src > 1000000, "[Kicia loader] HttpGet failed or truncated, got: " .. tostring(type(src) == "string" and #src or src))
print("[Kicia loader] fetched " .. #src .. " bytes")
local function rep(s, from, to, name)
    local pat = from:gsub("([%[%]%(%)%.%+%-%*%?%^%$%%])", "%%%1")
    local out, n = s:gsub(pat, function() return to end)
    if n == 0 then
        warn("[Kicia loader] patch SKIPPED: " .. name)
        return s
    end
    print("[Kicia loader] patch applied: " .. name .. " x" .. tostring(n))
    return out
end
src = rep(src, "if not game:IsLoaded() then game.Loaded:Wait() end\n",
    "if not game:IsLoaded() then game.Loaded:Wait() end\ndo\nlocal _t0 = os.clock()\nwhile not game:GetService(\"Players\").LocalPlayer and os.clock() - _t0 < 60 do task.wait() end\nend\n",
    "localplayer-wait")
src = rep(src, "_ps:WaitForChild(\"Controllers\", 30)",
    "_ps:WaitForChild(\"Controllers\", 60)",
    "controllers-wait")
src = rep(src, "while os.clock() - _wt1 < 45 do",
    "while os.clock() - _wt1 < 120 do",
    "alive-cap")
src = rep(src, "print(\"[Kicia] client alive, booting ...\")",
    "do\nlocal _chF = _lp.Character\nlocal _spawnedFinal = _chF ~= nil and _chF:FindFirstChildOfClass(\"Humanoid\") ~= nil\nif not _spawnedFinal then\nwarn(\"[Kicia] ABORTED: client never spawned a character - rejoin and run the script again\")\nreturn\nend\nend\nprint(\"[Kicia] client alive, booting ...\")",
    "spawn-gate")
src = rep(src, "tbl17.j1()(bootFn())",
    "local _bootOk = false\nfor _try = 1, 3 do\nlocal _ok, _err = pcall(function() tbl17.j1()(bootFn()) end)\nif _ok then _bootOk = true break end\nwarn(\"[Kicia] boot attempt \" .. _try .. \" failed: \" .. tostring(_err))\ntask.wait(5)\nend\nif not _bootOk then warn(\"[Kicia] boot failed after retries - rejoin and run again\") end",
    "boot-retry")
src = rep(src, "local v110 = clonefn(K.fn(\"setrawmetatable\")) or setmetatable",
    "local v110 = clonefn(K.fn(\"setrawmetatable\")) or function() return false end",
    "v110-fallback")
src = rep(src, "if type(v) ~= \"function\" then pcall(function() v = _G[name] end) end\n    return type(v) == \"function\" and v or nil\nend",
    "if type(v) ~= \"function\" then pcall(function() v = _G[name] end) end\nif type(v) ~= \"function\" then pcall(function() v = getfenv()[name] end) end\nreturn type(v) == \"function\" and v or nil\nend",
    "kfn-env")
src = rep(src, "local v112 = clonefn(v111(game).__newindex)\nlocal v113 = clonefn(v111(game).__index)",
    "local v112, v113\ndo\nlocal _mt = nil\npcall(function() _mt = v111(game) end)\nif type(_mt) ~= \"table\" then _mt = nil end\nlocal _ni = _mt and _mt.__newindex or nil\nif type(_ni) ~= \"function\" then _ni = nil end\nv112 = _ni and clonefn(_ni) or function(obj, key, val) if obj ~= nil then obj[key] = val end end\nlocal _ix = _mt and _mt.__index or nil\nif type(_ix) ~= \"function\" then _ix = nil end\nv113 = _ix and clonefn(_ix) or function(obj, key) if obj ~= nil then return obj[key] end end\nend",
    "meta-guards")
src = rep(src, "local physicsRepRootRef, v119 = v107(v104, arg, \"PhysicsRepRootRef\", arg2)\nsetthreadidentity(v118)\n\nif not physicsRepRootRef then\nerror(v119, 0)\nend",
    "local physicsRepRootRef, v119\nif type(v104) == \"function\" then\nphysicsRepRootRef, v119 = v107(v104, arg, \"PhysicsRepRootRef\", arg2)\nif not physicsRepRootRef then\nlocal _ref2 = cloneref(arg2)\nphysicsRepRootRef, v119 = v107(v104, arg, \"PhysicsRepRootRef\", _ref2)\nend\nif not physicsRepRootRef then\nphysicsRepRootRef, v119 = v107(v104, arg2, \"PhysicsRepRootRef\", arg)\nend\nend\nif not physicsRepRootRef then\nlocal _id8 = getthreadidentity and getthreadidentity() or 8\nsetthreadidentity(8)\nphysicsRepRootRef, v119 = v107(function()\narg.PhysicsRepRootRef = arg2\nreturn true\nend)\nsetthreadidentity(_id8)\nend\nsetthreadidentity(v118)\n\nif tbl17._kRageDebug then\ntbl17._kdbg(\"physref\", \"set=\", physicsRepRootRef ~= nil, tostring(v119))\nend\nif not physicsRepRootRef and not tbl17._kPhysWarned then\ntbl17._kPhysWarned = true\nwarn(\"[Kicia] PhysicsRepRootRef not settable - glue continues without it: \" .. tostring(v119))\nend",
    "physicsrep-fallback")
src = rep(src, "local data = v120.Data\nlocal get = v118.get\nlocal set = v118.set\n",
    "local data = v120.Data\nlocal get = v118.get\nlocal set = v118.set\ntbl17.aimHumanizerCfg = function() local ok, c = pcall(function() return data.Aimbot.Humanizer end); if ok then return c end return nil end\n",
    "humanizer-bridge")
src = rep(src, "index2._UpdateAim = function(arg, arg2, arg3, arg4)\n",
    "local function _kpred(hitbox, point)\nlocal cfg = tbl17.aimHumanizerCfg and tbl17.aimHumanizerCfg()\nif cfg == nil or not cfg.Prediction or type(point) ~= \"Vector3\" or hitbox == nil then return point end\nlocal ok, res = pcall(function()\nlocal cam = workspace.CurrentCamera\nlocal vel = hitbox.AssemblyLinearVelocity\nlocal world = hitbox.Position + vel * (cfg.PredictionTime or 0.12)\nlocal sp = cam:WorldToViewportPoint(world)\nif type(sp) ~= \"Vector3\" then return nil end\nreturn Vector2.new(sp.X, sp.Y)\nend)\nif ok and res ~= nil then return res end\nreturn point\nend\nindex2._UpdateAim = function(arg, arg2, arg3, arg4)\n",
    "prediction-helper")
src = rep(src, "v136 = arg._computeTargetPoint(workspace.CurrentCamera, v133(), v135)\n",
    "v136 = _kpred(v135, arg._computeTargetPoint(workspace.CurrentCamera, v133(), v135))\n",
    "ctpt-wrap")
src = rep(src, "arg._aimApplier:Apply(v136 or arg._computeTargetPoint(workspace.CurrentCamera, v133(), v135), arg2, arg4.Mode, v86[34])",
    "arg._aimApplier:Apply(_kpred(v135, v136 or arg._computeTargetPoint(workspace.CurrentCamera, v133(), v135)), arg2, arg4.Mode, v86[34])",
    "apply-wrap")
src = rep(src, "index2.Apply = function(l,I,W,N,P)if N.Type==\"Lock\"then l:_Lock(I);elseif N.Type==\"Linear\"then l:_Linear(I,N.Speed);elseif N.Type==\"AI\"then if P then l:_Ai(I,W,N.Speed);else l:_Linear(I,N.Speed);end;elseif N.Type==\"Spring\"then l:_Spring(I,W,N.Speed);elseif N.Type==\"SigmaMouse\"then l:_SigmaMouse(I,W);end;end",
    "index2.Apply = function(l,I,W,N,P)\nlocal cfg = tbl17.aimHumanizerCfg and tbl17.aimHumanizerCfg() or nil\nlocal N2 = N\nif cfg ~= nil and cfg.SpeedMultiplier ~= nil and cfg.SpeedMultiplier ~= 1 then\nN2 = { Type = N.Type, Speed = N.Speed * cfg.SpeedMultiplier }\nend\nlocal jitX, jitY = 0, 0\nif cfg ~= nil and cfg.Jitter then\nlocal js = cfg.JitterStrength or 6\nlocal jv = cfg.JitterSpeed or 2.5\nlocal t = os.clock() * jv\njitX = (math.sin(t * 1.7) + math.sin(t * 0.93 + 1.3) + math.sin(t * 2.3 + 4.1)) * js * 0.33\njitY = (math.cos(t * 1.31) + math.sin(t * 0.77 + 2.1) + math.cos(t * 2.11 + 0.7)) * js * 0.33\nend\nlocal hasPost = cfg ~= nil and (cfg.Smoothing == true or cfg.EaseOut == true)\nif not hasPost and jitX == 0 and jitY == 0 and N2 == N then\nif N.Type==\"Lock\"then l:_Lock(I);elseif N.Type==\"Linear\"then l:_Linear(I,N.Speed);elseif N.Type==\"AI\"then if P then l:_Ai(I,W,N.Speed);else l:_Linear(I,N.Speed);end;elseif N.Type==\"Spring\"then l:_Spring(I,W,N.Speed);elseif N.Type==\"SigmaMouse\"then l:_SigmaMouse(I,W);end\nreturn\nend\nlocal target = Vector2.new(I.X + jitX, I.Y + jitY)\nlocal rawX, rawY = nil, nil\nlocal origMove = l._move\nl._move = function(dx, dy) rawX, rawY = dx, dy end\nif N2.Type==\"Lock\"then l:_Lock(target);elseif N2.Type==\"Linear\"then l:_Linear(target,N2.Speed);elseif N2.Type==\"AI\"then if P then l:_Ai(target,W,N2.Speed);else l:_Linear(target,N2.Speed);end;elseif N2.Type==\"Spring\"then l:_Spring(target,W,N2.Speed);elseif N.Type==\"SigmaMouse\"then l:_SigmaMouse(target,W);end\nl._move = origMove\nif rawX == nil then return end\nlocal dx, dy = rawX, rawY\nif hasPost then\nlocal dt = W\nif type(dt) ~= \"number\" or dt <= 0 then dt = 0.016 end\nif dt > 0.1 then dt = 0.1 end\nlocal amt = math.clamp(cfg.SmoothingAmount or 0.35, 0, 0.95)\nlocal base = 0.85\nif cfg.Smoothing then base = 1 - amt end\nlocal pw = cfg.EaseOut and (cfg.EaseOutPower or 2) or 1\nif pw < 1 then pw = 1 end\nlocal alpha = 1 - (1 - math.clamp(base * (dt / 0.016), 0, 0.999)) ^ pw\ndx = dx * alpha\ndy = dy * alpha\nend\norigMove(dx, dy)\nend",
    "humanized-apply")
src = rep(src, "SwitchDelay = v86[186],\nReactionTime = v86[186],\nMode = { Type = \"Linear\", Speed = 0.1 },\n}",
    "SwitchDelay = v86[186],\nReactionTime = v86[186],\nMode = { Type = \"Linear\", Speed = 0.1 },\nHumanizer = { SpeedMultiplier = 1, EaseOut = false, EaseOutPower = 2, Smoothing = false, SmoothingAmount = 0.35, Prediction = false, PredictionTime = 0.12, Jitter = false, JitterStrength = 6, JitterSpeed = 2.5 },\n}",
    "defaults-humanizer")
src = rep(src, "arg.TargetLock = nil\nv116(arg, \"Aimbot\", fn39)\nv116(arg, \"SilentAim\", fn40)",
    "arg.TargetLock = nil\nv116(arg, \"Aimbot\", function(arg2)\nif type(arg2) == \"table\" and type(arg2.Humanizer) ~= \"table\" then\narg2.Humanizer = { SpeedMultiplier = 1, EaseOut = false, EaseOutPower = 2, Smoothing = false, SmoothingAmount = 0.35, Prediction = false, PredictionTime = 0.12, Jitter = false, JitterStrength = 6, JitterSpeed = 2.5 }\nend\nend)\nv116(arg, \"Aimbot\", fn39)\nv116(arg, \"SilentAim\", fn40)",
    "migration-humanizer")
src = rep(src, "e:AddGroup({Source=E,Option=\"Spring\"}):AddSlider({Label=\"Spring Speed\",Min=0.01,Max=1,Step=0.01,Config={\"Aimbot\",\"Mode\",\"Speed\"}});",
    "e:AddGroup({Source=E,Option=\"Spring\"}):AddSlider({Label=\"Spring Speed\",Min=0.01,Max=1,Step=0.01,Config={\"Aimbot\",\"Mode\",\"Speed\"}});\ne:AddGroup({Source=E,Option=\"SigmaMouse\"}):AddSlider({Label=\"Sigma Mouse Speed\",Min=0.01,Max=1,Step=0.01,Config={\"Aimbot\",\"Mode\",\"Speed\"}});\ne:AddDivider({Label=\"Humanizer\"});\ne:AddSlider({Label=\"Speed Multiplier\",Min=0.1,Max=3,Step=0.05,Default=1,Config={\"Aimbot\",\"Humanizer\",\"SpeedMultiplier\"}});\ne:AddToggle({Label=\"Ease Out\",Config={\"Aimbot\",\"Humanizer\",\"EaseOut\"}});\ne:AddSlider({Label=\"Ease Out Power\",Min=1.2,Max=5,Step=0.1,Default=2,Config={\"Aimbot\",\"Humanizer\",\"EaseOutPower\"}});\ne:AddToggle({Label=\"Smoothing\",Config={\"Aimbot\",\"Humanizer\",\"Smoothing\"}});\ne:AddSlider({Label=\"Smoothing Amount\",Min=0,Max=0.95,Step=0.01,Default=0.35,Config={\"Aimbot\",\"Humanizer\",\"SmoothingAmount\"}});\ne:AddToggle({Label=\"Prediction\",Config={\"Aimbot\",\"Humanizer\",\"Prediction\"}});\ne:AddSlider({Label=\"Prediction Time (s)\",Min=0,Max=0.5,Step=0.01,Default=0.12,Config={\"Aimbot\",\"Humanizer\",\"PredictionTime\"}});\ne:AddToggle({Label=\"Human Jitter\",Config={\"Aimbot\",\"Humanizer\",\"Jitter\"}});\ne:AddSlider({Label=\"Jitter Strength (px)\",Min=0,Max=30,Step=0.5,Default=6,Config={\"Aimbot\",\"Humanizer\",\"JitterStrength\"}});\ne:AddSlider({Label=\"Jitter Speed\",Min=0.5,Max=8,Step=0.5,Default=2.5,Config={\"Aimbot\",\"Humanizer\",\"JitterSpeed\"}});",
    "ui-humanizer")
src = rep(src, "c={\"Lock\",\"Linear\",\"Spring\"};table.insert(c,3,\"AI\");",
    "c={\"Lock\",\"Linear\",\"Spring\"};table.insert(c,3,\"AI\");table.insert(c,\"SigmaMouse\");",
    "ui-sigmamode")
src = rep(src, "index2._AttemptLoadHook = function(arg)\ndo return v117.VoidOk end\nif arg._isHookLoaded then\nreturn v117.VoidOk\nend\n\nif v120 == nil then\nreturn v117.err(\"WalkSpeed\", \"function_lookup\", \"Failed to find `_GetWalkSpeed`\")\nend",
    "index2._AttemptLoadHook = function(arg)\nif arg._isHookLoaded then\nreturn v117.VoidOk\nend\n\nif v120 == nil then\nreturn arg:_kHumanoidFallback()\nend",
    "ws-dead-revive")
src = rep(src, "if v121 == nil then\nreturn v117.err(\"WalkSpeed\", \"upvalue_search\", \"Failed to find `BASE_WALKSPEED` upvalue\")\nend",
    "if v121 == nil then\nreturn arg:_kHumanoidFallback()\nend",
    "ws-upvalue-fallback")
src = rep(src, "debug.setupvalue(v120, v121, setmetatable({}, { __index = function(arg2, arg3)",
    "local _okS = pcall(function() debug.setupvalue(v120, v121, setmetatable({}, { __index = function(arg2, arg3)",
    "ws-setupopen-wrap")
src = rep(src, "game:GetService(\"Players\").LocalPlayer:Kick(\"Unexpected behavior (client physics 1)\")\nreturn nil\nend }))",
    "return v102(v122, arg3)\nend }))",
    "ws-kick-passthrough")
src = rep(src, "end }))\n\narg._isHookLoaded = true\nreturn v117.VoidOk\nend\n\nindex2.SetMultiplierEnabled",
    "end })) end)\nif not _okS then\nreturn arg:_kHumanoidFallback()\nend\narg._isHookLoaded = true\nreturn v117.VoidOk\nend\n\nindex2.SetMultiplierEnabled",
    "ws-close-wrap")
src = rep(src, "index2.SetMultiplierEnabled = function(arg, multiplierEnabled)\narg._multiplierEnabled = multiplierEnabled\nreturn arg:_AttemptLoadHook()\nend",
    "index2._kHumanoidFallback = function(arg)\nif arg._kFallback then\nreturn v117.VoidOk\nend\narg._kFallback = true\nlocal _run = game:GetService(\"RunService\")\nlocal _players = game:GetService(\"Players\")\narg._trove:Add(_run.Heartbeat:Connect(function()\nlocal _lp = _players.LocalPlayer\nlocal _ch = _lp and _lp.Character\nlocal _hum = _ch and _ch:FindFirstChildOfClass(\"Humanoid\")\nif _hum == nil then return end\nif arg._multiplierEnabled then\n_hum.WalkSpeed = 16 * (arg._multiplier or 1)\narg._kLastApplied = true\nelseif arg._kLastApplied then\narg._kLastApplied = false\n_hum.WalkSpeed = 16\nend\nend))\nreturn v117.VoidOk\nend\n\nindex2.SetMultiplierEnabled = function(arg, multiplierEnabled)\narg._multiplierEnabled = multiplierEnabled\nreturn arg:_AttemptLoadHook()\nend",
    "ws-fallback-fn")
src = rep(src, "index2.SetMultiplierEnabled = function(arg, isEnabled)\narg._isEnabled = isEnabled\nreturn arg:_AttemptLoadHook()\nend",
    "index2._kHumanoidFallback = function(arg)\nif arg._kFallback then\nreturn v116.VoidOk\nend\narg._kFallback = true\nlocal _run = game:GetService(\"RunService\")\nlocal _players = game:GetService(\"Players\")\narg._trove:Add(_run.Heartbeat:Connect(function()\nlocal _lp = _players.LocalPlayer\nlocal _ch = _lp and _lp.Character\nlocal _hum = _ch and _ch:FindFirstChildOfClass(\"Humanoid\")\nif _hum == nil then return end\nif arg._isEnabled then\n_hum.UseJumpPower = true\n_hum.JumpPower = 50 * (arg._multiplier or 1)\nend\nend))\nreturn v116.VoidOk\nend\n\nindex2.SetMultiplierEnabled = function(arg, isEnabled)\narg._isEnabled = isEnabled\narg:_kHumanoidFallback()\nreturn arg:_AttemptLoadHook()\nend",
    "jumppower-fallback")
src = rep(src, "local hitboxHead = arg2:WaitForChild(\"HitboxHead\", math.huge)\nlocal hitboxBody = arg2:WaitForChild(\"HitboxBody\", math.huge)\nlocal hitboxHeadSmall = arg2:WaitForChild(\"HitboxHeadSmall\", math.huge)\nlocal hitboxBodySmall = arg2:WaitForChild(\"HitboxBodySmall\", math.huge)",
    "local function _kfindHitbox(name, fallbacks)\nlocal p = arg2:FindFirstChild(name)\nif p ~= nil then return p end\nfor _, fb in ipairs(fallbacks) do\np = arg2:FindFirstChild(fb)\nif p ~= nil then\nwarn(\"[Kicia] hitbox '\" .. name .. \"' missing - using fallback '\" .. fb .. \"'\")\nreturn p\nend\nend\nreturn nil\nend\nlocal hitboxHead = _kfindHitbox(\"HitboxHead\", { \"Head\" }) or humanoidRootPart\nlocal hitboxBody = _kfindHitbox(\"HitboxBody\", { \"UpperTorso\", \"Torso\" }) or humanoidRootPart\nlocal hitboxHeadSmall = _kfindHitbox(\"HitboxHeadSmall\", { \"Head\" }) or hitboxHead\nlocal hitboxBodySmall = _kfindHitbox(\"HitboxBodySmall\", { \"UpperTorso\", \"Torso\" }) or hitboxBody",
    "hitbox-fallback")
src = rep(src, "index2.Build = function(arg)\narg._inventory = {}",
    "local function _kfindCosmetics(lib)\nif type(lib) ~= \"table\" then return nil end\nlocal direct = v102(lib, \"Cosmetics\")\nif type(direct) == \"table\" then return direct end\nlocal getFn = v102(lib, \"GetCosmetics\")\nif type(getFn) == \"function\" then\nlocal ok, r = pcall(getFn, lib)\nif ok and type(r) == \"table\" then return r end\nend\nfor _, v in pairs(lib) do\nif type(v) == \"table\" then\nlocal n = 0\nfor _, e in pairs(v) do\nif type(e) == \"table\" and e.Type ~= nil and e.Rarity ~= nil then\nn = n + 1\nif n >= 5 then return v end\nend\nend\nend\nend\nreturn nil\nend\nindex2.Build = function(arg)\narg._inventory = {}",
    "cosmetics-helper")
src = rep(src, "for k, v119 in v102(cosmeticLibrary, \"Cosmetics\"), nil, nil do\nlocal v120 = v102(v119, \"Type\")",
    "local _kcos = _kfindCosmetics(cosmeticLibrary)\nif _kcos == nil then\nwarn(\"[Kicia] CosmeticLibrary.Cosmetics not found - cosmetics tab will be empty\")\nend\nfor k, v119 in pairs(_kcos or {}) do\nlocal v120 = v102(v119, \"Type\")",
    "cosmetics-loop")
src = rep(src, "index2._Load = function(arg)\ndo return v116.VoidOk end\nif arg._restore ~= nil then\nreturn v116.VoidOk\nend\nlocal input = v102(clientItem, \"Input\")",
    "index2._Load = function(arg)\nif arg._restore ~= nil then\nreturn v116.VoidOk\nend\nif clientItem == nil then\nreturn v116.err(\"InputHook\", \"function_lookup\", \"Failed to find Input in prototype\")\nend\nlocal input = v102(clientItem, \"Input\")",
    "inputhook-revive")
src = rep(src, "index2._LoadJointsHook = function(arg)\ndo return v115.VoidOk end\nif arg._jointsRestore ~= nil then\nreturn v115.VoidOk\nend\nlocal update = v102(clientFighterCharacterJoints, \"Update\")",
    "index2._LoadJointsHook = function(arg)\nif arg._jointsRestore ~= nil then\nreturn v115.VoidOk\nend\nif clientFighterCharacterJoints == nil then\nreturn v115.err(\"ViewAngleDriver\", \"function_lookup\", \"Joints.Update method not found\")\nend\nlocal update = v102(clientFighterCharacterJoints, \"Update\")",
    "viewangle-joints-revive")
src = rep(src, "index2._LoadReplicationHook = function(arg)\ndo return v115.VoidOk end\nif arg._replicationRestore ~= nil then\nreturn v115.VoidOk\nend\nlocal v118 = getmetatable(fighterController)",
    "index2._LoadReplicationHook = function(arg)\nif arg._replicationRestore ~= nil then\nreturn v115.VoidOk\nend\nif fighterController == nil then\nreturn v115.err(\"ViewAngleDriver\", \"get_metatable\", \"FighterController metatable not found\")\nend\nlocal v118 = getmetatable(fighterController)",
    "viewangle-replication-revive")
src = rep(src, "index2._Load = function(arg)\ndo return v117.VoidOk end\nif arg._restore ~= nil then\nreturn v117.VoidOk\nend\nlocal v122 = v121",
    "index2._Load = function(arg)\nif arg._restore ~= nil then\nreturn v117.VoidOk\nend\nif v121 == nil then\nreturn v117.err(\"StateHook\", \"function_lookup\", \"_UpdateServerState not found\")\nend\nlocal v122 = v121",
    "statehook-revive")
src = rep(src, "for k, v115 in next, v102(tbl17.aS().CosmeticLibrary, \"Cosmetics\"), nil do\nlocal v116 = v102(v115, \"Type\")\nlocal image = v102(v115, \"Image\")",
    "local _kLib = tbl17.aS().CosmeticLibrary\nlocal _kCos = type(_kLib) == \"table\" and v102(_kLib, \"Cosmetics\") or nil\nif type(_kCos) ~= \"table\" then\nwarn(\"[Kicia] eT: CosmeticLibrary.Cosmetics missing - cosmetic maps empty\")\n_kCos = {}\nend\nfor k, v115 in next, _kCos, nil do\nlocal v116 = v102(v115, \"Type\")\nlocal image = v102(v115, \"Image\")",
    "et-safe")
src = rep(src, "for k in v102(itemLibrary, \"Items\"), nil, nil do\ntbl18[k] = v86[34]\nend",
    "local _kItems = v102(itemLibrary, \"Items\")\nif type(_kItems) == \"table\" then\nfor k in _kItems, nil, nil do\ntbl18[k] = v86[34]\nend\nend",
    "itemnames-safe")
src = rep(src, "arg._enabled = enabled\nv112(workspace, \"FallenPartsDestroyHeight\", enabled and (0/0) or fallenPartsDestroyHeight)",
    "arg._enabled = enabled\npcall(v112, workspace, \"FallenPartsDestroyHeight\", enabled and (0/0) or fallenPartsDestroyHeight)",
    "rage-enable-pcall")
src = rep(src, "local tbl17: { [string]: any } = { cache = {} }",
    "local tbl17: { [string]: any } = { cache = {} }\ntbl17._kRageDebug = true\ntbl17._kdbgT = {}\ntbl17._kdbg = function(key, ...)\nlocal _t = os.clock()\nif tbl17._kdbgT[key] == nil or _t - tbl17._kdbgT[key] > 1 then\ntbl17._kdbgT[key] = _t\nprint(\"[Kdbg] \" .. key, ...)\nend\nend",
    "dbg-init")
src = rep(src, "if mode == \"Translocate\" and arg._reloadGun == nil and (v130 == nil or v130.Type ~= \"Reload\") then",
    "if mode == \"Translocate\" and arg._reloadGun == nil and (v130 == nil or v130.Type ~= \"Reload\") then\ntbl17._kdbg(\"translocate-early\", \"action=\", v130 and v130.Type or \"nil\")",
    "dbg-translocate")
src = rep(src, "local v131 = arg:_Plan(arg2, v130, target, state.RootPart, clientCFrame, mode)\narg:_ApplyPlan(v131, target, innerContext)",
    "tbl17._kdbg(\"update\", \"action=\", v130 and v130.Type or \"nil\", \"target=\", target ~= nil, \"mode=\", mode)\nlocal v131 = arg:_Plan(arg2, v130, target, state.RootPart, clientCFrame, mode)\ntbl17._kdbg(\"plan\", \"CFrame=\", typeof(v131.CFrame), \"WeaponAction=\", v131.WeaponAction ~= nil, \"ViewAngles=\", v131.ViewAngles ~= nil)\narg:_ApplyPlan(v131, target, innerContext)",
    "dbg-plan")
src = rep(src, "local weaponAction = v131.WeaponAction\n\nif weaponAction ~= nil then\nweaponAction()\n",
    "local weaponAction = v131.WeaponAction\n\nif weaponAction ~= nil then\ntbl17._kdbg(\"weapon-action\", \"invoking\")\nweaponAction()\n",
    "dbg-weapon-action")
src = rep(src, "index2._Plan = function(arg, arg2, arg3, arg4, arg5, arg6, arg7)\nlocal flag19 = arg4 ~= nil and not arg._spatialLimitGate:Tick(arg4)",
    "index2._Plan = function(arg, arg2, arg3, arg4, arg5, arg6, arg7)\nlocal flag19 = arg4 ~= nil and not arg._spatialLimitGate:Tick(arg4)\ntbl17._kdbg(\"spatial-gate\", \"allowsFire=\", flag19, \"target=\", arg4 ~= nil)",
    "dbg-spatial")
src = rep(src, "if not arg._shootLock:ShouldFire(arg6, arg2 * ragebot.ShootFrames) then\nlocal random2 = math.random",
    "if not arg._shootLock:ShouldFire(arg6, arg2 * ragebot.ShootFrames) then\ntbl17._kdbg(\"hitscan-gate\", \"gate=\", tostring(arg6))\nlocal random2 = math.random",
    "dbg-hitscan-gate")
src = rep(src, "return n, function()\narg4:ShootEncoded(v121, v122, hitboxHead, tbl22)\nend",
    "tbl17._kdbg(\"hitscan-fire\", \"encoding shot\")\nreturn n, function()\narg4:ShootEncoded(v121, v122, hitboxHead, tbl22)\nend",
    "dbg-hitscan-fire")
src = rep(src, "if now2 < arg._hitboxWindowUntil then\nreturn n, fn37(v121, v122), function()\narg4:HeavyAttackEncoded(v126, v127, hitboxHead, tbl22)\nend\nend",
    "if now2 < arg._hitboxWindowUntil then\ntbl17._kdbg(\"melee-window\", \"in backstab window\")\nreturn n, fn37(v121, v122), function()\narg4:HeavyAttackEncoded(v126, v127, hitboxHead, tbl22)\nend\nend",
    "dbg-melee-window")
src = rep(src, "if not arg._shootLock:ShouldFire(arg5, arg2 * ragebot.ShootFrames) then\nreturn fn36(), nil, nil\nend",
    "if not arg._shootLock:ShouldFire(arg5, arg2 * ragebot.ShootFrames) then\ntbl17._kdbg(\"melee-gate\", \"gate=\", tostring(arg5))\nreturn fn36(), nil, nil\nend",
    "dbg-melee-gate")
src = rep(src, "if now2 < arg._attackCooldown then\nreturn fn36(), nil, nil\nend",
    "if now2 < arg._attackCooldown then\ntbl17._kdbg(\"melee-cooldown\", \"waiting\")\nreturn fn36(), nil, nil\nend",
    "dbg-melee-cooldown")
src = rep(src, "if arg4.Name == \"Knife\" then\narg:_RecordBackstab()",
    "if arg4.Name == \"Knife\" then\ntbl17._kdbg(\"melee-knife\", \"backstab\")\narg:_RecordBackstab()",
    "dbg-melee-knife")
src = rep(src, "return n, nil, function()\narg4:AttackEncoded(v126, v127, hitboxHead, tbl22)\nend",
    "tbl17._kdbg(\"melee-fire\", \"encoding attack\")\nreturn n, nil, function()\narg4:AttackEncoded(v126, v127, hitboxHead, tbl22)\nend",
    "dbg-melee-fire")
src = rep(src, "v117(arg3, \"CFrame\", CFrame.new(cframe.Position))\nreturn cframe",
    "v117(arg3, \"CFrame\", CFrame.new(cframe.Position))\ntbl17._kdbg(\"glue-teleport\", \"head -> far cframe\")\nreturn cframe",
    "dbg-glue-teleport")
src = rep(src, "Stability=0.15,ShootFrames=1,PrioritizeHackers=false,",
    [[Stability=0.15,ShootFrames=1,PrioritizeHackers=false,RagebotV2={Enabled=false,AutoTarget=true,TargetPriority="Crosshair",MaxDistance=2000,HitPart="Head",ShootAttempts=1,Prediction=true,PredictionMult=1.2,VoidSpam=false,VoidShootTime=1,VoidHideTime=1,Status=true},FrieRage={Enabled=false,AutoTarget=true,HitPart="Head",TargetPriority="Closest",Evasion=false,HitPartJitter=false,ShootAttempts=1,Status=true},AuroraRage={Enabled=false,AutoTarget=true,HitPart="Head",TargetPriority="Closest",Strategy="Aggressive",Underground=false,HealthSave=false,HealthSaveThreshold=10,ShootAttempts=1,Status=true},]],
    "cfg-elisium")
src = rep(src, "Flickbot={Enabled=false,",
    [[NebulaCounter={ Enabled = false, Mode = "ue counter", Hud = true, KiciaCycleMs = 50, KiciaFlyMs = 25, KiciaBoost = 100000, KiciaBoostMs = 600, KiciaFlySpeed = 15000, KiciaZigAmp = 400, KiciaZigFreq = 8, KiciaDepth = 6, KiciaRadius = 30, VoidSpeed = 3000, Legits = true, Bots = true, MaxLegits = 1, LegitDelay = 3, LegitStay = 35, LegitGap = 50, LegitLead = 6, BotStay = 35, BotGap = 50, BotLead = 6 },Flickbot={Enabled=false,]],
    "cfg-nebula")
src = rep(src, "do -- be",
    [[do
local function fn35()
local store = tbl17.bG()
local trove = tbl17.k()
local players = cloneref(game:GetService("Players"))
local K2 = { t0 = 0, boostAt = 0, fly = Vector3.zero, stop = nil, stopIdx = -1, spawn = nil, list = {}, last = nil }
local UE = { voidState = 2, voidT = 0, lastRandTp = 0 }
local function cfg(n) local c = store.Data.NebulaCounter return c and c[n] end
local function cycleTimes()
local cycle = math.max(cfg("KiciaCycleMs") or 50, 5) / 1000
local fly = math.min((cfg("KiciaFlyMs") or 25) / 1000, cycle * 0.95)
return cycle, fly
end
local function buildSpawnList(spawn)
K2.spawn = spawn K2.list = {}
local depth = cfg("KiciaDepth") or 6
local radius = cfg("KiciaRadius") or 30
local rng = Random.new()
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local char = players.LocalPlayer.Character
if char then params.FilterDescendantsInstances = { char } end
for _ = 1, 60 do
if #K2.list >= 16 then break end
local angle = rng:NextNumber(0, math.pi * 2)
local dist = rng:NextNumber(4, math.max(radius, 5))
local origin = spawn + Vector3.new(math.cos(angle) * dist, 8, math.sin(angle) * dist)
local hit = workspace:Raycast(origin, Vector3.new(0, -30, 0), params)
if hit and hit.Normal.Y > 0.7 then
K2.list[#K2.list + 1] = hit.Position - Vector3.new(0, depth, 0)
end
end
end
local function resolveStopPos(mode, spawn)
local fallback = spawn - Vector3.new(0, cfg("KiciaDepth") or 6, 0)
if mode ~= "Solix counter" then return fallback end
if K2.spawn ~= spawn then buildSpawnList(spawn) end
local n = #K2.list
if n == 0 then return fallback end
local idx = math.random(1, n)
if n > 1 and idx == K2.last then idx = idx % n + 1 end
K2.last = idx
return K2.list[idx]
end
local function kiciaSolixInit(root, now)
K2.t0 = now K2.boostAt = now
K2.spawn = root.Position K2.fly = root.Position
K2.stop, K2.stopIdx = nil, -1
end
local function kiciaSolixStep(mode, root, dt)
local now = os.clock()
local t = now - K2.t0
local cycle, flyWindow = cycleTimes()
local flying = (t % cycle) < flyWindow
if now >= K2.boostAt then
if flying then K2.fly += Vector3.new(0, cfg("KiciaBoost") or 100000, 0) end
K2.boostAt = now + (cfg("KiciaBoostMs") or 600) / 1000
end
if not flying then
local idx = math.floor(t / cycle)
if idx ~= K2.stopIdx or not K2.stop then
K2.stopIdx = idx K2.stop = resolveStopPos(mode, K2.spawn)
end
root.CFrame = CFrame.new(K2.stop) * CFrame.Angles(math.pi / 2, 0, 0)
else
local zig = math.cos(t * (cfg("KiciaZigFreq") or 8)) * (cfg("KiciaZigAmp") or 400) * dt
K2.fly += Vector3.new(zig, (cfg("KiciaFlySpeed") or 15000) * dt, 0)
root.CFrame = CFrame.new(K2.fly) * CFrame.Angles(-math.pi / 2, 0, 0)
end
root.AssemblyLinearVelocity = Vector3.zero
end
local index2 = {} index2.__index = index2
index2.new = function()
local hud = Instance.new("ScreenGui")
hud.Name = "NebulaHUD" hud.ResetOnSpawn = false hud.DisplayOrder = 90
hud.Parent = K.hudParent()
local lbl = Instance.new("TextLabel")
lbl.AnchorPoint = Vector2.new(0.5, 0)
lbl.Position = UDim2.new(0.5, 0, 0, 60)
lbl.Size = UDim2.fromOffset(340, 24)
lbl.BackgroundTransparency = 0.5
lbl.BackgroundColor3 = Color3.new(0, 0, 0)
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.Font = Enum.Font.Code lbl.TextSize = 14
lbl.Text = "Nebula: off" lbl.Visible = false
lbl.Parent = hud
return setmetatable({ _trove = trove.new("nebula_counter"), _hud = lbl, _started = false, _mode = nil, _status = "off" }, index2)
end
index2.Update = function(arg, dt)
local on = cfg("Enabled")
if on and store.Data.Ragebot and store.Data.Ragebot.Enabled then
store:Set({"Ragebot", "Enabled"}, false)
end
local showHud = cfg("Hud")
arg._hud.Visible = on and showHud
if not on then
if arg._started then arg._started, arg._mode = false, nil end
arg._status = "off" arg._hud.Text = "Nebula: off"
return
end
local player = players.LocalPlayer
local char = player and player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if not (root and hum) then
arg._status = "no character" arg._hud.Text = "Nebula: no character"
return
end
local mode = cfg("Mode") or "ue counter"
if arg._started and arg._mode and mode ~= arg._mode then
arg._status = ("restart to switch to %s"):format(mode)
mode = arg._mode
end
if not arg._started then
arg._started, arg._mode = true, mode
if mode == "Kicia counter" or mode == "Solix counter" then kiciaSolixInit(root, os.clock()) end
end
if mode == "Kicia counter" or mode == "Solix counter" then
pcall(kiciaSolixStep, mode, root, dt)
arg._status = mode
else
hum.PlatformStand = true
hum.WalkSpeed = 0
local now = os.clock()
if UE.voidState == 1 then
if now - UE.voidT >= 15 then UE.voidState, UE.voidT = 2, now end
pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, cfg("VoidSpeed") or 3000, 0) end)
if now - UE.lastRandTp >= 10 then
UE.lastRandTp = now
pcall(function()
root.CFrame = CFrame.new(root.Position + Vector3.new(math.random(-2500,2500), math.random(500,1200), math.random(-2500,2500))) * CFrame.Angles(-math.pi/2,0,0)
end)
end
else
local y = root.Position.Y
pcall(function()
root.CFrame = CFrame.new(root.Position.X, y - (y - (y - 1000)) * 0.5, root.Position.Z) * CFrame.Angles(-math.pi/2,0,0)
end)
UE.voidState, UE.voidT, UE.lastRandTp = 1, now, now
end
arg._status = "in the void"
end
arg._hud.Text = ("Nebula [%s]: %s"):format(arg._mode or "?", arg._status)
end
index2.Stop = function(arg)
arg._started, arg._mode, arg._status = false, nil, "off"
local p = players.LocalPlayer
local c = p and p.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
if r then pcall(function() r.AssemblyLinearVelocity = Vector3.zero end) end
end
index2.Destroy = function(arg) arg:Stop() arg._trove:Destroy() end
return index2
end
tbl17.nbc = function()
local nbc = tbl17.cache.nbc
if not nbc then nbc = { c = fn35() } tbl17.cache.nbc = nbc end
return nbc.c
end
end

do
local function fn35()
return function(grid)
local function P(...) local t = { "NebulaCounter" } for i = 1, select("#", ...) do t[#t+1] = select(i, ...) end return t end
local u = grid:AddSection({ Title = "Nebula Counter", Side = "right" })
u:AddToggle({ Label = "Enable Counter", Config = P("Enabled") })
u:AddDropdown({ Label = "Mode", Options = { "ue counter", "Kicia counter", "Solix counter" }, Labels = { ["ue counter"] = "UE Counter", ["Kicia counter"] = "Kicia Counter", ["Solix counter"] = "Solix Counter" }, Config = P("Mode") })
u:AddToggle({ Label = "Show HUD", Config = P("Hud") })
u:AddSlider({ Label = "UE Void Speed", Min = 0, Max = 20000, Config = P("VoidSpeed") })
u:AddSlider({ Label = "Kicia Cycle (ms)", Min = 5, Max = 500, Config = P("KiciaCycleMs") })
u:AddSlider({ Label = "Kicia Fly Window (ms)", Min = 5, Max = 500, Config = P("KiciaFlyMs") })
u:AddSlider({ Label = "Kicia Fly Speed", Min = 100, Max = 50000, Config = P("KiciaFlySpeed") })
u:AddSlider({ Label = "Kicia Boost", Min = 0, Max = 1000000, Config = P("KiciaBoost") })
u:AddSlider({ Label = "Kicia Boost Window (ms)", Min = 50, Max = 5000, Config = P("KiciaBoostMs") })
u:AddSlider({ Label = "Kicia Zig Amp", Min = 0, Max = 2000, Config = P("KiciaZigAmp") })
u:AddSlider({ Label = "Kicia Zig Freq", Min = 1, Max = 30, Config = P("KiciaZigFreq") })
u:AddSlider({ Label = "Stop Depth", Min = 0, Max = 30, Config = P("KiciaDepth") })
u:AddSlider({ Label = "Solix Stop Radius", Min = 5, Max = 200, Config = P("KiciaRadius") })
return u
end
end
tbl17.nbUI = function()
local nbUI = tbl17.cache.nbUI
if not nbUI then nbUI = { c = fn35() } tbl17.cache.nbUI = nbUI end
return nbUI.c
end
end

do
local function fn35()
return function(grid)
local function P(...) local t = { "Ragebot", "RagebotV2" } for i = 1, select("#", ...) do t[#t+1] = select(i, ...) end return t end
local u = grid:AddSection({ Title = "Ragebot V2", Side = "left" })
u:AddToggle({ Label = "Enable Ragebot V2", Config = P("Enabled") })
u:AddToggle({ Label = "Auto Target", Config = P("AutoTarget") })
u:AddDropdown({ Label = "Target Priority", Options = { "Crosshair", "Closest", "Lowest Health" }, Config = P("TargetPriority") })
u:AddSlider({ Label = "Max Distance", Min = 100, Max = 5000, Step = 50, Config = P("MaxDistance") })
u:AddDropdown({ Label = "Hit Part", Options = { "Head", "HumanoidRootPart", "Torso", "UpperTorso", "Closest", "Random" }, Config = P("HitPart") })
u:AddSlider({ Label = "Shoot Attempts", Min = 1, Max = 3, Step = 1, Config = P("ShootAttempts") })
u:AddToggle({ Label = "Prediction", Config = P("Prediction") })
u:AddSlider({ Label = "Prediction Mult", Min = 0.1, Max = 3, Step = 0.1, Config = P("PredictionMult") })
u:AddToggle({ Label = "Void Spam", Config = P("VoidSpam") })
u:AddSlider({ Label = "Void Attack (s)", Min = 0.1, Max = 2, Step = 0.1, Config = P("VoidShootTime") })
u:AddSlider({ Label = "Void Hide (s)", Min = 0.1, Max = 2, Step = 0.1, Config = P("VoidHideTime") })
u:AddToggle({ Label = "Status HUD", Config = P("Status") })
return u
end
end
tbl17.elUI = function()
local c = tbl17.cache.elUI
if not c then c = { c = fn35() } tbl17.cache.elUI = c end
return c.c
end
end

do
local function fn35()
local store = tbl17.bG()
local trove = tbl17.k()
local Players = cloneref(game:GetService("Players"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local Workspace = cloneref(game:GetService("Workspace"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local player = Players.LocalPlayer
local function cfg(n) local r = store.Data.Ragebot local c = r and r.RagebotV2 return c and c[n] end
local function rb2On()
local r = store.Data.Ragebot
local e = r and r.RagebotV2
if not e or not e.Enabled then return false end
local kb = r.Keybind
if kb ~= nil and kb.State == false then return false end
return true
end
local function hitpartfromname(char, partName)
if partName == "Closest" then
local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not myRoot then return char:FindFirstChild("Head") end
local best, bestD = nil, math.huge
for _, part in pairs(char:GetChildren()) do
if part:IsA("BasePart") then
local d = (part.Position - myRoot.Position).Magnitude
if d < bestD then bestD = d best = part end
end
end
return best or char:FindFirstChild("Head")
elseif partName == "Random" then
local opts = { "Head", "HumanoidRootPart", "UpperTorso" }
return char:FindFirstChild(opts[math.random(#opts)]) or char:FindFirstChild("Head")
else
return char:FindFirstChild(partName) or char:FindFirstChild("Head")
end
end
local function isteammate(targetplayer)
if not targetplayer then return false end
return player:GetAttribute("TeamID") == targetplayer:GetAttribute("TeamID")
end
local function valid(char)
if not char or not char.Parent then return false end
local hum = char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return false end
if not char:FindFirstChild("HumanoidRootPart") then return false end
local tp = Players:GetPlayerFromCharacter(char)
if not tp or isteammate(tp) then return false end
return true
end
local index2 = {}
index2.__index = index2
index2.new = function()
local hud = Instance.new("ScreenGui")
hud.Name = "RagebotV2HUD"
hud.ResetOnSpawn = false
hud.DisplayOrder = 95
hud.Parent = K.hudParent()
local lbl = Instance.new("TextLabel")
lbl.AnchorPoint = Vector2.new(0.5, 0)
lbl.Position = UDim2.new(0.5, 0, 0, 84)
lbl.Size = UDim2.fromOffset(340, 20)
lbl.BackgroundTransparency = 0.5
lbl.BackgroundColor3 = Color3.new(0, 0, 0)
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.Font = Enum.Font.Code
lbl.TextSize = 13
lbl.Text = "Ragebot V2: off"
lbl.Visible = false
lbl.Parent = hud
return setmetatable({
_trove = trove.new("ragebot_v2"),
_hud = lbl,
_modules = nil,
_localfighter = nil,
_oldcamupdate = nil,
_hooked = false,
_character = nil,
_immune = false,
_csync = false,
_orbit = { angle = 0, serverpos = nil, savedpos = nil, connection = nil },
_pred = { velocity = Vector3.zero, lastpos = nil, lasttime = 0 },
_void = { phase = nil, lastswitch = 0, dur = 0 },
_state = { outofammo = false },
}, index2)
end
index2.hookmodules = function(arg)
if arg._modules then return true end
local ok1, fighter = pcall(function() return require(player.PlayerScripts.Controllers.FighterController) end)
local ok2, camcontrol = pcall(function() return require(player.PlayerScripts.Controllers.CameraController) end)
local ok3, enums = pcall(function() return require(ReplicatedStorage.Modules.EnumLibrary) end)
local ok4, utility = pcall(function() return require(ReplicatedStorage.Modules.Utility) end)
if not (ok1 and ok2 and ok3 and ok4) then return false end
arg._modules = { fighter = fighter, camcontrol = camcontrol, enums = enums, utility = utility }
arg._localfighter = fighter.LocalFighter
if not arg._hooked then
arg._hooked = true
local oldupdate = camcontrol.Update
arg._oldcamupdate = oldupdate
camcontrol.Update = function(...)
if arg._csync and arg._localfighter and arg._localfighter.Entity and arg._localfighter.Entity.RootPart and arg._orbit.savedpos then
pcall(function() arg._localfighter.Entity.RootPart.CFrame = arg._orbit.savedpos end)
end
return oldupdate(...)
end
end
return true
end
index2.nearest = function(arg)
local camera = Workspace.CurrentCamera
if not camera then return nil end
local okm, mp = pcall(function() return UserInputService:GetMouseLocation() end)
local priority = cfg("TargetPriority") or "Crosshair"
local maxDist = tonumber(cfg("MaxDistance")) or 2000
local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local best, bestD, bestHp = nil, priority == "Crosshair" and 500 or math.huge, math.huge
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character and valid(p.Character) then
local part = p.Character:FindFirstChild(cfg("HitPart") or "Head") or p.Character:FindFirstChild("Head")
if part then
local wd = nil
if myRoot then
wd = (part.Position - myRoot.Position).Magnitude
if wd > maxDist then continue end
end
if priority == "Lowest Health" then
local hum = p.Character:FindFirstChildOfClass("Humanoid")
if hum and hum.Health < bestHp then bestHp = hum.Health best = p.Character end
elseif priority == "Closest" and wd ~= nil then
if wd < bestD then bestD = wd best = p.Character end
else
local ok, scr, on = pcall(function() return camera:WorldToViewportPoint(part.Position) end)
if ok and on and okm then
local d = (Vector2.new(scr.X, scr.Y) - mp).Magnitude
if d < bestD then bestD = d best = p.Character end
end
end
end
end
end
return best
end
index2.surface = function(arg)
if not arg._csync then return end
arg._csync = false
if arg._orbit.connection then
arg._orbit.connection:Disconnect()
arg._orbit.connection = nil
end
if arg._orbit.savedpos and arg._localfighter and arg._localfighter.Entity and arg._localfighter.Entity.RootPart then
pcall(function() arg._localfighter.Entity.RootPart.CFrame = arg._orbit.savedpos end)
end
arg._orbit.serverpos, arg._orbit.savedpos = nil, nil
arg._void.phase = nil
end
index2.startsync = function(arg)
if arg._csync or arg._immune then return end
if not arg._character or not valid(arg._character) then return end
if not arg._localfighter or not arg._localfighter.Entity or not arg._localfighter.Entity.RootPart then return end
arg._csync = true
arg._orbit.savedpos = arg._localfighter.Entity.RootPart.CFrame
arg._orbit.connection = RunService.Heartbeat:Connect(function(dt)
if not arg._csync then return end
if arg._immune or not arg._character or not valid(arg._character) then arg:surface() return end
if not arg._localfighter or not arg._localfighter.Entity or not arg._localfighter.Entity.RootPart then arg:surface() return end
if cfg("VoidSpam") and (arg._void.phase == "hide" or arg._state.outofammo) then
local x, z = math.random(-10000, 10000), math.random(-10000, 10000)
arg._orbit.serverpos = Vector3.new(x, -99999999999, z)
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
return
end
local root = arg._character:FindFirstChild("HumanoidRootPart")
if not root then arg:surface() return end
arg._orbit.angle = arg._orbit.angle + (9000 * dt)
arg._orbit.serverpos = root.Position + Vector3.new(0, 1, 0)
arg._orbit.savedpos = arg._localfighter.Entity.RootPart.CFrame
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
end)
end
index2.settarget = function(arg, char)
if not char then return end
arg._character = char
local root = char:FindFirstChild("HumanoidRootPart")
arg._immune = root ~= nil and root:FindFirstChild("Attachment") ~= nil
if not arg._immune then arg:startsync() end
end
index2.cleartarget = function(arg)
arg._character = nil
arg:surface()
end
index2.tickammo = function(arg)
if not arg._localfighter or not arg._localfighter.EquippedItem then
arg._state.outofammo = false
return
end
local item = arg._localfighter.EquippedItem
local ok, cur = pcall(function() return item:Get("CurrentAmmo") or item:Get("Ammo") end)
arg._state.outofammo = (ok and cur ~= nil) and cur <= 0 or false
end
index2.predict = function(arg, part, origin)
if not part then return Vector3.zero end
if not cfg("Prediction") then return part.Position end
local now = tick()
local d = now - arg._pred.lasttime
if d > 0 and d < 0.1 and arg._pred.lastpos then
local inst = (part.Position - arg._pred.lastpos) / d
arg._pred.velocity = arg._pred.velocity:Lerp(inst, 0.6)
end
arg._pred.lastpos = part.Position
arg._pred.lasttime = now
local dist = (part.Position - origin).Magnitude
local traveltime = dist / 3000
local mult = cfg("PredictionMult") or 1.2
return part.Position + (arg._pred.velocity * traveltime * mult)
end
index2.autoshoot = function(arg)
if not arg._character or arg._immune then return end
if cfg("VoidSpam") and arg._void.phase == "hide" then return end
if arg._state.outofammo then return end
if not arg._localfighter or not arg._localfighter.EquippedItem then return end
local part = hitpartfromname(arg._character, cfg("HitPart") or "Head")
if not part then return end
local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local shootPos = (arg._csync and arg._orbit.serverpos) or (root and root.Position) or Vector3.zero
local targetPos = arg:predict(part, shootPos)
local equipped = arg._localfighter.EquippedItem
local objId = equipped:Get("ObjectID")
if not objId then return end
local data = {
[utf8.char(1)] = {
[utf8.char(0)] = arg._modules.utility:EncodeCFrame(CFrame.new(shootPos, targetPos)),
[utf8.char(1)] = arg._modules.utility:EncodeCFrame(CFrame.new(shootPos, targetPos)),
[utf8.char(2)] = part,
[utf8.char(3)] = arg._modules.utility:EncodeCFrame(CFrame.new(0.43, 0.25, 0.42)),
},
}
local attempts = math.clamp(math.floor(cfg("ShootAttempts") or 1), 1, 3)
for _ = 1, attempts do
pcall(function()
ReplicatedStorage.Remotes.Replication.Fighter.UseItem:FireServer(objId, arg._modules.enums:ToEnum("StartShooting"), data, nil)
end)
end
end
index2.updatevoidspam = function(arg)
if not cfg("VoidSpam") then
arg._void.phase = nil
return
end
local now = tick()
if not arg._void.phase then
arg._void.phase = "shoot"
arg._void.dur = math.clamp(cfg("VoidShootTime") or 1, 0.1, 2)
arg._void.lastswitch = now
return
end
if now - arg._void.lastswitch >= arg._void.dur then
if arg._void.phase == "shoot" then
arg._void.phase = "hide"
arg._void.dur = math.clamp(cfg("VoidHideTime") or 1, 0.1, 2)
else
arg._void.phase = "shoot"
arg._void.dur = math.clamp(cfg("VoidShootTime") or 1, 0.1, 2)
end
arg._void.lastswitch = now
end
end
index2.Update = function(arg, dt)
local on = rb2On()
arg._hud.Visible = on and cfg("Status") or false
if not on then
if arg._character then arg:cleartarget() end
arg._hud.Text = "Ragebot V2: off"
return
end
if not arg:hookmodules() then
arg._hud.Text = "Ragebot V2: modules unavailable"
return
end
arg:tickammo()
arg:updatevoidspam()
if cfg("AutoTarget") then
if not arg._character or not valid(arg._character) then
local t = arg:nearest()
if t then arg:settarget(t) end
end
elseif arg._character and not valid(arg._character) then
arg:cleartarget()
end
if arg._character then
local root = arg._character:FindFirstChild("HumanoidRootPart")
local atRoot = root ~= nil and root:FindFirstChild("Attachment") ~= nil
if atRoot ~= arg._immune then
arg._immune = atRoot
if arg._immune then arg:surface() else arg:startsync() end
end
if not arg._immune then
arg:autoshoot()
end
end
if cfg("Status") then
local status
if not arg._character then
status = "idle"
elseif arg._immune then
status = "target immune"
elseif cfg("VoidSpam") and arg._void.phase == "hide" then
status = "void hide"
else
status = "attacking"
end
arg._hud.Text = ("Ragebot V2: %s"):format(status)
end
end
index2.Destroy = function(arg)
arg:cleartarget()
if arg._oldcamupdate and arg._modules and arg._modules.camcontrol then
pcall(function() arg._modules.camcontrol.Update = arg._oldcamupdate end)
end
arg._trove:Destroy()
end
return index2
end
tbl17.elcore = function()
local c = tbl17.cache.rb2core
if not c then c = { c = fn35() } tbl17.cache.rb2core = c end
return c.c
end
end

do
local function fn35()
return function(grid)
local function P(...) local t = { "Ragebot", "FrieRage" } for i = 1, select("#", ...) do t[#t+1] = select(i, ...) end return t end
local u = grid:AddSection({ Title = "Frie Rage", Side = "left" })
u:AddToggle({ Label = "Auto Target", Config = P("AutoTarget") })
u:AddDropdown({ Label = "Target Priority", Options = { "Closest", "Lowest Health", "Furthest" }, Config = P("TargetPriority") })
u:AddDropdown({ Label = "Hit Part", Options = { "Head", "HumanoidRootPart", "Torso", "UpperTorso", "Closest", "Random" }, Config = P("HitPart") })
u:AddToggle({ Label = "Hit Part Jitter", Config = P("HitPartJitter") })
u:AddSlider({ Label = "Shoot Attempts", Min = 1, Max = 3, Step = 1, Config = P("ShootAttempts") })
u:AddToggle({ Label = "Evasion", Config = P("Evasion") })
u:AddToggle({ Label = "Status HUD", Config = P("Status") })
return u
end
end
tbl17.frUI = function()
local c = tbl17.cache.frUI
if not c then c = { c = fn35() } tbl17.cache.frUI = c end
return c.c
end
end

do -- arUI
local function fn35()
return function(grid)
local function P(...) local t = { "Ragebot", "AuroraRage" } for i = 1, select("#", ...) do t[#t+1] = select(i, ...) end return t end
local u = grid:AddSection({ Title = "Aurora Rage", Side = "left" })
u:AddToggle({ Label = "Auto Target", Config = P("AutoTarget") })
u:AddDropdown({ Label = "Target Priority", Options = { "Closest", "Lowest Health", "Furthest" }, Config = P("TargetPriority") })
u:AddDropdown({ Label = "Strategy", Options = { "Aggressive", "Balanced", "Passive" }, Config = P("Strategy") })
u:AddDropdown({ Label = "Hit Part", Options = { "Head", "HumanoidRootPart", "Torso", "UpperTorso", "Closest", "Random" }, Config = P("HitPart") })
u:AddSlider({ Label = "Shoot Attempts", Min = 1, Max = 3, Step = 1, Config = P("ShootAttempts") })
u:AddToggle({ Label = "Underground Attack", Config = P("Underground") })
u:AddToggle({ Label = "Health Save", Config = P("HealthSave") })
u:AddSlider({ Label = "Health Save Threshold", Min = 1, Max = 50, Step = 1, Config = P("HealthSaveThreshold") })
u:AddToggle({ Label = "Status HUD", Config = P("Status") })
return u
end
end
tbl17.arUI = function()
local c = tbl17.cache.arUI
if not c then c = { c = fn35() } tbl17.cache.arUI = c end
return c.c
end
end

do
local function fn35()
local store = tbl17.bG()
local trove = tbl17.k()
local Players = cloneref(game:GetService("Players"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local Workspace = cloneref(game:GetService("Workspace"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local player = Players.LocalPlayer
local function cfg(n) local r = store.Data.Ragebot local c = r and r.FrieRage return c and c[n] end
local function frOn()
local r = store.Data.Ragebot
local e = r and r.FrieRage
if not e or not e.Enabled then return false end
local kb = r.Keybind
if kb ~= nil and kb.State == false then return false end
return true
end
local HIT_PARTS_JITTER = { "Head", "Torso", "UpperTorso" }
local function hitpartfromname(char, partName)
if partName == "Closest" then
local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not myRoot then return char:FindFirstChild("Head") end
local best, bestD = nil, math.huge
for _, part in pairs(char:GetChildren()) do
if part:IsA("BasePart") then
local d = (part.Position - myRoot.Position).Magnitude
if d < bestD then bestD = d best = part end
end
end
return best or char:FindFirstChild("Head")
elseif partName == "Random" then
local opts = { "Head", "HumanoidRootPart", "UpperTorso" }
return char:FindFirstChild(opts[math.random(#opts)]) or char:FindFirstChild("Head")
else
return char:FindFirstChild(partName) or char:FindFirstChild("Head")
end
end
local function isteammate(targetplayer)
if not targetplayer then return false end
return player:GetAttribute("TeamID") == targetplayer:GetAttribute("TeamID")
end
local function valid(char)
if not char or not char.Parent then return false end
local hum = char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return false end
if not char:FindFirstChild("HumanoidRootPart") then return false end
local tp = Players:GetPlayerFromCharacter(char)
if not tp or isteammate(tp) then return false end
return true
end
local index2 = {}
index2.__index = index2
index2.new = function()
local hud = Instance.new("ScreenGui")
hud.Name = "FrieRageHUD"
hud.ResetOnSpawn = false
hud.DisplayOrder = 95
hud.Parent = K.hudParent()
local lbl = Instance.new("TextLabel")
lbl.AnchorPoint = Vector2.new(0.5, 0)
lbl.Position = UDim2.new(0.5, 0, 0, 104)
lbl.Size = UDim2.fromOffset(340, 20)
lbl.BackgroundTransparency = 0.5
lbl.BackgroundColor3 = Color3.new(0, 0, 0)
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.Font = Enum.Font.Code
lbl.TextSize = 13
lbl.Text = "Frie Rage: off"
lbl.Visible = false
lbl.Parent = hud
return setmetatable({
_trove = trove.new("frie_rage"),
_hud = lbl,
_modules = nil,
_localfighter = nil,
_oldcamupdate = nil,
_hooked = false,
_character = nil,
_immune = false,
_csync = false,
_orbit = { serverpos = nil, savedpos = nil, connection = nil, evadeAt = 0, evadeOffset = Vector3.zero },
_state = { outofammo = false },
}, index2)
end
index2.hookmodules = function(arg)
if arg._modules then return true end
local ok1, fighter = pcall(function() return require(player.PlayerScripts.Controllers.FighterController) end)
local ok2, camcontrol = pcall(function() return require(player.PlayerScripts.Controllers.CameraController) end)
local ok3, enums = pcall(function() return require(ReplicatedStorage.Modules.EnumLibrary) end)
local ok4, utility = pcall(function() return require(ReplicatedStorage.Modules.Utility) end)
if not (ok1 and ok2 and ok3 and ok4) then return false end
arg._modules = { fighter = fighter, camcontrol = camcontrol, enums = enums, utility = utility }
arg._localfighter = fighter.LocalFighter
if not arg._hooked then
arg._hooked = true
local oldupdate = camcontrol.Update
arg._oldcamupdate = oldupdate
camcontrol.Update = function(...)
if arg._csync and arg._localfighter and arg._localfighter.Entity and arg._localfighter.Entity.RootPart and arg._orbit.savedpos then
pcall(function() arg._localfighter.Entity.RootPart.CFrame = arg._orbit.savedpos end)
end
return oldupdate(...)
end
end
return true
end
index2.candidates = function(arg)
local list = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character and valid(p.Character) then
table.insert(list, p.Character)
end
end
return list
end
index2.pickTarget = function(arg)
local list = arg:candidates()
if #list == 0 then return nil end
local priority = cfg("TargetPriority") or "Closest"
if priority == "Lowest Health" then
local best, bestHp = nil, math.huge
for _, char in ipairs(list) do
local hum = char:FindFirstChildOfClass("Humanoid")
if hum and hum.Health < bestHp then bestHp = hum.Health best = char end
end
return best
end
local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if priority == "Furthest" and myRoot then
local best, bestD = nil, -1
for _, char in ipairs(list) do
local root = char:FindFirstChild("HumanoidRootPart")
if root then
local d = (root.Position - myRoot.Position).Magnitude
if d > bestD then bestD = d best = char end
end
end
return best
end
local camera = Workspace.CurrentCamera
if not camera then return list[1] end
local mp = UserInputService:GetMouseLocation()
local best, bestD = nil, 500
for _, char in ipairs(list) do
local part = char:FindFirstChild("Head")
if part then
local ok, scr, on = pcall(function() return camera:WorldToViewportPoint(part.Position) end)
if ok and on then
local d = (Vector2.new(scr.X, scr.Y) - mp).Magnitude
if d < bestD then bestD = d best = char end
end
end
end
return best or list[1]
end
index2.surface = function(arg)
if not arg._csync then return end
arg._csync = false
if arg._orbit.connection then
arg._orbit.connection:Disconnect()
arg._orbit.connection = nil
end
if arg._orbit.savedpos and arg._localfighter and arg._localfighter.Entity and arg._localfighter.Entity.RootPart then
pcall(function() arg._localfighter.Entity.RootPart.CFrame = arg._orbit.savedpos end)
end
arg._orbit.serverpos, arg._orbit.savedpos = nil, nil
end
index2.startsync = function(arg)
if arg._csync or arg._immune then return end
if not arg._character or not valid(arg._character) then return end
if not arg._localfighter or not arg._localfighter.Entity or not arg._localfighter.Entity.RootPart then return end
arg._csync = true
arg._orbit.savedpos = arg._localfighter.Entity.RootPart.CFrame
arg._orbit.connection = RunService.Heartbeat:Connect(function(dt)
if not arg._csync then return end
if arg._immune or not arg._character or not valid(arg._character) then arg:surface() return end
if not arg._localfighter or not arg._localfighter.Entity or not arg._localfighter.Entity.RootPart then arg:surface() return end
if arg._state.outofammo then
local x, z = math.random(-10000, 10000), math.random(-10000, 10000)
arg._orbit.serverpos = Vector3.new(x, -99999999999, z)
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
return
end
local root = arg._character:FindFirstChild("HumanoidRootPart")
if not root then arg:surface() return end
if cfg("Evasion") then
local now = tick()
if now >= arg._orbit.evadeAt then
arg._orbit.evadeAt = now + 0.15
arg._orbit.evadeOffset = Vector3.new(math.random(-6, 6), math.random(0, 4), math.random(-6, 6))
end
else
arg._orbit.evadeOffset = Vector3.zero
end
arg._orbit.serverpos = root.Position + Vector3.new(0, 1, 0) + arg._orbit.evadeOffset
arg._orbit.savedpos = arg._localfighter.Entity.RootPart.CFrame
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
end)
end
index2.settarget = function(arg, char)
if not char then return end
arg._character = char
local root = char:FindFirstChild("HumanoidRootPart")
arg._immune = root ~= nil and root:FindFirstChild("Attachment") ~= nil
if not arg._immune then arg:startsync() end
end
index2.cleartarget = function(arg)
arg._character = nil
arg:surface()
end
index2.tickammo = function(arg)
if not arg._localfighter or not arg._localfighter.EquippedItem then
arg._state.outofammo = false
return
end
local item = arg._localfighter.EquippedItem
local ok, cur = pcall(function() return item:Get("CurrentAmmo") or item:Get("Ammo") end)
arg._state.outofammo = (ok and cur ~= nil) and cur <= 0 or false
end
index2.autoshoot = function(arg)
if not arg._character or arg._immune then return end
if arg._state.outofammo then return end
if not arg._localfighter or not arg._localfighter.EquippedItem then return end
local hitPartName = cfg("HitPart") or "Head"
if cfg("HitPartJitter") then
hitPartName = HIT_PARTS_JITTER[math.random(#HIT_PARTS_JITTER)]
end
local part = hitpartfromname(arg._character, hitPartName)
if not part then return end
local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local shootPos = (arg._csync and arg._orbit.serverpos) or (root and root.Position) or Vector3.zero
local targetPos = part.Position
local equipped = arg._localfighter.EquippedItem
local objId = equipped:Get("ObjectID")
if not objId then return end
local data = {
[utf8.char(1)] = {
[utf8.char(0)] = arg._modules.utility:EncodeCFrame(CFrame.new(shootPos, targetPos)),
[utf8.char(1)] = arg._modules.utility:EncodeCFrame(CFrame.new(shootPos, targetPos)),
[utf8.char(2)] = part,
[utf8.char(3)] = arg._modules.utility:EncodeCFrame(CFrame.new(0.43, 0.25, 0.42)),
},
}
local attempts = math.clamp(math.floor(cfg("ShootAttempts") or 1), 1, 3)
for _ = 1, attempts do
pcall(function()
ReplicatedStorage.Remotes.Replication.Fighter.UseItem:FireServer(objId, arg._modules.enums:ToEnum("StartShooting"), data, nil)
end)
end
end
index2.Update = function(arg, dt)
local on = frOn()
arg._hud.Visible = on and cfg("Status") or false
if not on then
if arg._character then arg:cleartarget() end
arg._hud.Text = "Frie Rage: off"
return
end
if not arg:hookmodules() then
arg._hud.Text = "Frie Rage: modules unavailable"
return
end
arg:tickammo()
if cfg("AutoTarget") then
if not arg._character or not valid(arg._character) then
local t = arg:pickTarget()
if t then arg:settarget(t) end
end
elseif arg._character and not valid(arg._character) then
arg:cleartarget()
end
if arg._character then
local root = arg._character:FindFirstChild("HumanoidRootPart")
local atRoot = root ~= nil and root:FindFirstChild("Attachment") ~= nil
if atRoot ~= arg._immune then
arg._immune = atRoot
if arg._immune then arg:surface() else arg:startsync() end
end
if not arg._immune then
arg:autoshoot()
end
end
if cfg("Status") then
local status
if not arg._character then
status = "idle"
elseif arg._immune then
status = "target immune"
else
status = "attacking (" .. (cfg("TargetPriority") or "Closest") .. ")"
end
arg._hud.Text = ("Frie Rage: %s"):format(status)
end
end
index2.Destroy = function(arg)
arg:cleartarget()
if arg._oldcamupdate and arg._modules and arg._modules.camcontrol then
pcall(function() arg._modules.camcontrol.Update = arg._oldcamupdate end)
end
arg._trove:Destroy()
end
return index2
end
tbl17.frcore = function()
local c = tbl17.cache.frcore
if not c then c = { c = fn35() } tbl17.cache.frcore = c end
return c.c
end
end

do -- arcore
local function fn35()
local store = tbl17.bG()
local trove = tbl17.k()
local Players = cloneref(game:GetService("Players"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local Workspace = cloneref(game:GetService("Workspace"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local player = Players.LocalPlayer
local function cfg(n) local r = store.Data.Ragebot local c = r and r.AuroraRage return c and c[n] end
local function arOn()
local r = store.Data.Ragebot
local e = r and r.AuroraRage
if not e or not e.Enabled then return false end
local kb = r.Keybind
if kb ~= nil and kb.State == false then return false end
return true
end

local function hitpartfromname(char, partName)
if partName == "Closest" then
local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not myRoot then return char:FindFirstChild("Head") end
local best, bestD = nil, math.huge
for _, part in pairs(char:GetChildren()) do
if part:IsA("BasePart") then
local d = (part.Position - myRoot.Position).Magnitude
if d < bestD then bestD = d best = part end
end
end
return best or char:FindFirstChild("Head")
elseif partName == "Random" then
local opts = { "Head", "HumanoidRootPart", "UpperTorso" }
return char:FindFirstChild(opts[math.random(#opts)]) or char:FindFirstChild("Head")
else
return char:FindFirstChild(partName) or char:FindFirstChild("Head")
end
end

local function isteammate(targetplayer)
if not targetplayer then return false end
return player:GetAttribute("TeamID") == targetplayer:GetAttribute("TeamID")
end

local function valid(char)
if not char or not char.Parent then return false end
local hum = char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return false end
if not char:FindFirstChild("HumanoidRootPart") then return false end
local tp = Players:GetPlayerFromCharacter(char)
if not tp or isteammate(tp) then return false end
return true
end

local index2 = {}
index2.__index = index2

index2.new = function()
local hud = Instance.new("ScreenGui")
hud.Name = "AuroraRageHUD"
hud.ResetOnSpawn = false
hud.DisplayOrder = 95
hud.Parent = K.hudParent()
local lbl = Instance.new("TextLabel")
lbl.AnchorPoint = Vector2.new(0.5, 0)
lbl.Position = UDim2.new(0.5, 0, 0, 124)
lbl.Size = UDim2.fromOffset(340, 20)
lbl.BackgroundTransparency = 0.5
lbl.BackgroundColor3 = Color3.new(0, 0, 0)
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.Font = Enum.Font.Code
lbl.TextSize = 13
lbl.Text = "Aurora Rage: off"
lbl.Visible = false
lbl.Parent = hud

return setmetatable({
_trove = trove.new("aurora_rage"),
_hud = lbl,
_modules = nil,
_localfighter = nil,
_oldcamupdate = nil,
_hooked = false,
_character = nil,
_immune = false,
_csync = false,
_orbit = { phase = 0, serverpos = nil, savedpos = nil, connection = nil },
_state = { outofammo = false },
}, index2)
end

index2.hookmodules = function(arg)
if arg._modules then return true end
local ok1, fighter = pcall(function() return require(player.PlayerScripts.Controllers.FighterController) end)
local ok2, camcontrol = pcall(function() return require(player.PlayerScripts.Controllers.CameraController) end)
local ok3, enums = pcall(function() return require(ReplicatedStorage.Modules.EnumLibrary) end)
local ok4, utility = pcall(function() return require(ReplicatedStorage.Modules.Utility) end)
if not (ok1 and ok2 and ok3 and ok4) then return false end
arg._modules = { fighter = fighter, camcontrol = camcontrol, enums = enums, utility = utility }
arg._localfighter = fighter.LocalFighter
if not arg._hooked then
arg._hooked = true
local oldupdate = camcontrol.Update
arg._oldcamupdate = oldupdate
camcontrol.Update = function(...)
if arg._csync and arg._localfighter and arg._localfighter.Entity and arg._localfighter.Entity.RootPart and arg._orbit.savedpos then
pcall(function() arg._localfighter.Entity.RootPart.CFrame = arg._orbit.savedpos end)
end
return oldupdate(...)
end
end
return true
end

index2.candidates = function(arg)
local list = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character and valid(p.Character) then
table.insert(list, p.Character)
end
end
return list
end

index2.pickTarget = function(arg)
local list = arg:candidates()
if #list == 0 then return nil end
local priority = cfg("TargetPriority") or "Closest"

if priority == "Lowest Health" then
local best, bestHp = nil, math.huge
for _, char in ipairs(list) do
local hum = char:FindFirstChildOfClass("Humanoid")
if hum and hum.Health < bestHp then bestHp = hum.Health best = char end
end
return best
end

local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if priority == "Furthest" and myRoot then
local best, bestD = nil, -1
for _, char in ipairs(list) do
local root = char:FindFirstChild("HumanoidRootPart")
if root then
local d = (root.Position - myRoot.Position).Magnitude
if d > bestD then bestD = d best = char end
end
end
return best
end

local camera = Workspace.CurrentCamera
if not camera then return list[1] end
local mp = UserInputService:GetMouseLocation()
local best, bestD = nil, 500
for _, char in ipairs(list) do
local part = char:FindFirstChild("Head")
if part then
local ok, scr, on = pcall(function() return camera:WorldToViewportPoint(part.Position) end)
if ok and on then
local d = (Vector2.new(scr.X, scr.Y) - mp).Magnitude
if d < bestD then bestD = d best = char end
end
end
end
return best or list[1]
end

index2.surface = function(arg)
if not arg._csync then return end
arg._csync = false
if arg._orbit.connection then
arg._orbit.connection:Disconnect()
arg._orbit.connection = nil
end
if arg._orbit.savedpos and arg._localfighter and arg._localfighter.Entity and arg._localfighter.Entity.RootPart then
pcall(function() arg._localfighter.Entity.RootPart.CFrame = arg._orbit.savedpos end)
end
arg._orbit.serverpos, arg._orbit.savedpos = nil, nil
end

index2.startsync = function(arg)
if arg._csync or arg._immune then return end
if not arg._character or not valid(arg._character) then return end
if not arg._localfighter or not arg._localfighter.Entity or not arg._localfighter.Entity.RootPart then return end
arg._csync = true
arg._orbit.savedpos = arg._localfighter.Entity.RootPart.CFrame
arg._orbit.connection = RunService.Heartbeat:Connect(function(dt)
if not arg._csync then return end
if arg._immune or not arg._character or not valid(arg._character) then arg:surface() return end
if not arg._localfighter or not arg._localfighter.Entity or not arg._localfighter.Entity.RootPart then arg:surface() return end

if arg._state.outofammo then
local x, z = math.random(-10000, 10000), math.random(-10000, 10000)
arg._orbit.serverpos = Vector3.new(x, -99999999999, z)
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
return
end

local root = arg._character:FindFirstChild("HumanoidRootPart")
if not root then arg:surface() return end

local strategy = cfg("Strategy") or "Aggressive"
local engaging = true
if strategy == "Passive" then
arg._orbit.phase = arg._orbit.phase + dt
engaging = (arg._orbit.phase % 2) < 0.6
elseif strategy == "Balanced" then
arg._orbit.phase = arg._orbit.phase + dt
engaging = (arg._orbit.phase % 1.4) < 0.9
end

if not engaging then
local x, z = math.random(-10000, 10000), math.random(-10000, 10000)
arg._orbit.serverpos = Vector3.new(x, -99999999999, z)
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
return
end

local vertical = cfg("Underground") and -4 or 1
arg._orbit.serverpos = root.Position + Vector3.new(0, vertical, 0)
arg._orbit.savedpos = arg._localfighter.Entity.RootPart.CFrame
pcall(function() arg._localfighter.Entity.RootPart.CFrame = CFrame.new(arg._orbit.serverpos) end)
end)
end

index2.settarget = function(arg, char)
if not char then return end
arg._character = char
local root = char:FindFirstChild("HumanoidRootPart")
arg._immune = root ~= nil and root:FindFirstChild("Attachment") ~= nil
if not arg._immune then arg:startsync() end
end

index2.cleartarget = function(arg)
arg._character = nil
arg:surface()
end

index2.tickammo = function(arg)
if not arg._localfighter or not arg._localfighter.EquippedItem then
arg._state.outofammo = false
return
end
local item = arg._localfighter.EquippedItem
local ok, cur = pcall(function() return item:Get("CurrentAmmo") or item:Get("Ammo") end)
arg._state.outofammo = (ok and cur ~= nil) and cur <= 0 or false
end

index2.autoshoot = function(arg)
if not arg._character or arg._immune then return end
if arg._state.outofammo then return end
if not arg._localfighter or not arg._localfighter.EquippedItem then return end

if cfg("HealthSave") then
local hum = arg._character:FindFirstChildOfClass("Humanoid")
local threshold = cfg("HealthSaveThreshold") or 10
if hum and hum.Health <= threshold then return end
end

local part = hitpartfromname(arg._character, cfg("HitPart") or "Head")
if not part then return end
local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local shootPos = (arg._csync and arg._orbit.serverpos) or (root and root.Position) or Vector3.zero
local targetPos = part.Position
local equipped = arg._localfighter.EquippedItem
local objId = equipped:Get("ObjectID")
if not objId then return end
local data = {
[utf8.char(1)] = {
[utf8.char(0)] = arg._modules.utility:EncodeCFrame(CFrame.new(shootPos, targetPos)),
[utf8.char(1)] = arg._modules.utility:EncodeCFrame(CFrame.new(shootPos, targetPos)),
[utf8.char(2)] = part,
[utf8.char(3)] = arg._modules.utility:EncodeCFrame(CFrame.new(0.43, 0.25, 0.42)),
},
}
local attempts = math.clamp(math.floor(cfg("ShootAttempts") or 1), 1, 3)
for _ = 1, attempts do
pcall(function()
ReplicatedStorage.Remotes.Replication.Fighter.UseItem:FireServer(objId, arg._modules.enums:ToEnum("StartShooting"), data, nil)
end)
end
end

index2.Update = function(arg, dt)
local on = arOn()
arg._hud.Visible = on and cfg("Status") or false
if not on then
if arg._character then arg:cleartarget() end
arg._hud.Text = "Aurora Rage: off"
return
end
if not arg:hookmodules() then
arg._hud.Text = "Aurora Rage: modules unavailable"
return
end
arg:tickammo()

if cfg("AutoTarget") then
if not arg._character or not valid(arg._character) then
local t = arg:pickTarget()
if t then arg:settarget(t) end
end
elseif arg._character and not valid(arg._character) then
arg:cleartarget()
end

if arg._character then
local root = arg._character:FindFirstChild("HumanoidRootPart")
local atRoot = root ~= nil and root:FindFirstChild("Attachment") ~= nil
if atRoot ~= arg._immune then
arg._immune = atRoot
if arg._immune then arg:surface() else arg:startsync() end
end
if not arg._immune then
arg:autoshoot()
end
end

if cfg("Status") then
local status
if not arg._character then
status = "idle"
elseif arg._immune then
status = "target immune"
else
status = "attacking (" .. (cfg("Strategy") or "Aggressive") .. ")"
end
arg._hud.Text = ("Aurora Rage: %s"):format(status)
end
end

index2.Destroy = function(arg)
arg:cleartarget()
if arg._oldcamupdate and arg._modules and arg._modules.camcontrol then
pcall(function() arg._modules.camcontrol.Update = arg._oldcamupdate end)
end
arg._trove:Destroy()
end

return index2
end
tbl17.arcore = function()
local c = tbl17.cache.arcore
if not c then c = { c = fn35() } tbl17.cache.arcore = c end
return c.c
end
end

do -- be]],
    "swiftnoob-modules")
src = rep(src, "if W.IsArcadeServer then  tbl17 .ie()(k);else  tbl17 .ih()(k);end;",
    [[if W.IsArcadeServer then  tbl17 .ie()(k);else  tbl17 .ih()(k);end;pcall(function() tbl17.elUI()(k);end);pcall(function() tbl17.frUI()(k);end);pcall(function() tbl17.arUI()(k);end);pcall(function() tbl17.nbUI()(k);end);]],
    "rage-tab-ui")
src = rep(src, "local _v223 = v147:Add(v159.new())",
    [[local _v223 = v147:Add(v159.new())
K.OobHookInst = _v223
do
local _kOkE, _kInstE = pcall(function() return tbl17.elcore().new() end)
if _kOkE and _kInstE then
K.ElisiumRageInst = v147:Add(_kInstE)
else
warn("[Kicia] Elisium Rage failed to start: " .. tostring(_kInstE))
end
local _kOkN, _kInstN = pcall(function() return tbl17.nbc().new() end)
if _kOkN and _kInstN then
K.NebulaInst = v147:Add(_kInstN)
else
warn("[Kicia] Nebula Counter failed to start: " .. tostring(_kInstN))
end
local _kOkF, _kInstF = pcall(function() return tbl17.frcore().new() end)
if _kOkF and _kInstF then
K.FrieRageInst = v147:Add(_kInstF)
else
warn("[Kicia] Frie Rage failed to start: " .. tostring(_kInstF))
end
local _kOkA, _kInstA = pcall(function() return tbl17.arcore().new() end)
if _kOkA and _kInstA then
K.AuroraRageInst = v147:Add(_kInstA)
else
warn("[Kicia] Aurora Rage failed to start: " .. tostring(_kInstA))
end
end

do
local _acbStore = tbl17.bG()
local _acbTrove = tbl17.k().new("KiciaAcBypass")
local _acbRS = cloneref(game:GetService("RunService"))
local _acbFallback = nil
local _acbOn = false
local _acbLast = 0
local function _acbWant()
local r = _acbStore.Data.Ragebot
local e = r and (r.RagebotV2 or r.ElisiumRage)
if e and e.Enabled then return true end
local n = _acbStore.Data.NebulaCounter
if n and n.Enabled then return true end
return false
end
local function _acbFindFallback()
local ok, mod = pcall(function() return require(game:GetService("ReplicatedStorage").Modules.OutOfBoundsMachine) end)
local fn = ok and type(mod) == "table" and rawget(mod, "IsOutOfBounds") or nil
if type(fn) ~= "function" then return nil end
for index, constant in ipairs(debug.getconstants(fn)) do
if constant == "RootPart" or constant == "RootPart " then
return { fn = fn, index = index }
end
end
return nil
end
local function _acbApply(on)
local hook = K.OobHookInst
local used = false
if hook and hook._target then
pcall(function() hook:SetClientCheckDisabled(on) end)
used = true
end
if not used then
if on and _acbFallback == nil then _acbFallback = _acbFindFallback() end
if _acbFallback then
pcall(function() debug.setconstant(_acbFallback.fn, _acbFallback.index, on and "RootPart " or "RootPart") end)
used = true
end
end
if used and not _acbOn then
print("[Kicia] AC bypass (client out-of-bounds check) " .. (on and "ENABLED" or "restored"))
elseif not used then
warn("[Kicia] AC bypass unavailable: OobHook target missing")
end
pcall(function()
local sf = setfflag or set_fflag
if type(sf) == "function" then sf("DFIntS2PhysicsSenderRate", on and "120" or "15") end
end)
end
_acbTrove:Connect(_acbRS.Heartbeat, function()
local now = os.clock()
if now - _acbLast < 0.5 then return end
_acbLast = now
local rb0 = _acbStore.Data.Ragebot
if type(rb0) == "table" and type(rb0.RagebotV2) ~= "table" then
pcall(function() _acbStore:Set({ "Ragebot", "RagebotV2" }, { Enabled = false, AutoTarget = true, TargetPriority = "Crosshair", MaxDistance = 2000, HitPart = "Head", ShootAttempts = 1, Prediction = true, PredictionMult = 1.2, VoidSpam = false, VoidShootTime = 1, VoidHideTime = 1, Status = true }) end)
end
if type(rb0.FrieRage) ~= "table" then
pcall(function() _acbStore:Set({ "Ragebot", "FrieRage" }, { Enabled = false, AutoTarget = true, HitPart = "Head", TargetPriority = "Closest", Evasion = false, HitPartJitter = false, ShootAttempts = 1, Status = true }) end)
end
if type(rb0.AuroraRage) ~= "table" then
pcall(function() _acbStore:Set({ "Ragebot", "AuroraRage" }, { Enabled = false, AutoTarget = true, HitPart = "Head", TargetPriority = "Closest", Strategy = "Aggressive", Underground = false, HealthSave = false, HealthSaveThreshold = 10, ShootAttempts = 1, Status = true }) end)
end
if type(_acbStore.Data.NebulaCounter) ~= "table" then
pcall(function() _acbStore:Set({ "NebulaCounter" }, { Enabled = false, Mode = "ue counter", Hud = true, KiciaCycleMs = 50, KiciaFlyMs = 25, KiciaBoost = 100000, KiciaBoostMs = 600, KiciaFlySpeed = 15000, KiciaZigAmp = 400, KiciaZigFreq = 8, KiciaDepth = 6, KiciaRadius = 30, VoidSpeed = 3000, Legits = true, Bots = true, MaxLegits = 1, LegitDelay = 3, LegitStay = 35, LegitGap = 50, LegitLead = 6, BotStay = 35, BotGap = 50, BotLead = 6 }) end)
end
local want = _acbWant()
if want then
local rb = _acbStore.Data.Ragebot
if rb and rb.Enabled then
pcall(function() _acbStore:Set({ "Ragebot", "Enabled" }, false) end)
end
end
if want ~= _acbOn then
_acbOn = want
_acbApply(want)
end
end)
K.onUnload(function()
if _acbOn then _acbApply(false) end
end)
end
]],
    "rage-instances")
src = rep(src, "v199:HeartbeatUpdate()\nv190:Update(arg2)",
    [[v199:HeartbeatUpdate()
v190:Update(arg2)
if K.NebulaInst then K.NebulaInst:Update(arg2) end]],
    "nebula-heartbeat")
src = rep(src, "Sliding={Enabled=false,Speed=10,Keybind={State=false,Kind=\"Always\",Bind=nil,ShowInList=true,Invisible=false}},Noclip=",
    "Sliding={Enabled=false,Speed=10,Keybind={State=false,Kind=\"Always\",Bind=nil,ShowInList=true,Invisible=false}},HyperSlide={Enabled=false,Keybind={State=false,Kind=\"Always\",Bind=nil,ShowInList=true,Invisible=false}},Noclip=",
    "hyperslide-config")
src = rep(src, 'l(N,"Sliding","Sliding",true,{Label="Multiplier",Min=1,Max=10,Step=0.01});',
    'l(N,"Sliding","Sliding",true,{Label="Multiplier",Min=1,Max=10,Step=0.01});I(N,"Hyper Slide",{"Always","Toggle","Hold"},{"Movement","HyperSlide"},true);',
    "hyperslide-ui")
src = rep(src, [[
do -- be]],
    [[
do -- hscore
local function fn35()
local store = tbl17.bG()
local trove = tbl17.k()
local Players = cloneref(game:GetService("Players"))
local Workspace = cloneref(game:GetService("Workspace"))
local player = Players.LocalPlayer

local function hsOn()
local settings = store.Data.Movement and store.Data.Movement.HyperSlide
if not settings or not settings.Enabled then return false end
local kb = settings.Keybind
if kb ~= nil and kb.State == false then return false end
return true
end

local index2 = {}
index2.__index = index2

index2.new = function()
return setmetatable({
_trove = trove.new("hyper_slide"),
_mech = nil,
_ceiling = nil,
_active = false,
_loading = false,
}, index2)
end

index2.ensure = function(arg)
if arg._active then return end
arg._active = true

if not arg._mech and not arg._loading then
arg._loading = true
task.spawn(function()
local ok1, scripts = pcall(function() return player:WaitForChild("PlayerScripts", 8) end)
local ctrl = ok1 and scripts and scripts:WaitForChild("Controllers", 8)
if ctrl then
local ok2, m = pcall(require, ctrl:WaitForChild("MechanicsController", 8))
if ok2 then arg._mech = m end
end
arg._loading = false
end)
end

if not arg._ceiling then
local ceiling = Instance.new("Part")
ceiling.Name = "HyperSlideCeiling"
ceiling.Size = Vector3.new(8, 0.3, 8)
ceiling.Anchored = true
ceiling.CanCollide = true
ceiling.Transparency = 1
ceiling.CanQuery = false
ceiling.CanTouch = false
ceiling.Material = Enum.Material.SmoothPlastic
ceiling.Parent = Workspace
arg._ceiling = ceiling
end
end

index2.teardown = function(arg)
if not arg._active then return end
arg._active = false
arg._mech = nil
if arg._ceiling then
pcall(function() arg._ceiling:Destroy() end)
arg._ceiling = nil
end
end

index2.Update = function(arg, dt)
if not hsOn() then
arg:teardown()
return
end
arg:ensure()
if not arg._mech or not arg._ceiling then return end

if arg._mech._sliding_cooldown and arg._mech._sliding_cooldown > 0 then
arg._mech._sliding_cooldown = 0
end

local char = player.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if root then
local hum = char:FindFirstChildOfClass("Humanoid")
local grounded = hum ~= nil and hum.FloorMaterial ~= Enum.Material.Air
arg._ceiling.CanCollide = grounded
if grounded then
arg._ceiling.CFrame = CFrame.new(root.Position + Vector3.new(0, 2.42, 0))
end
end
end

index2.Destroy = function(arg)
arg:teardown()
arg._trove:Destroy()
end

return index2
end
tbl17.hscore = function()
local c = tbl17.cache.hscore
if not c then c = { c = fn35() } tbl17.cache.hscore = c end
return c.c
end
end

do -- be]],
    "hyperslide-module")
src = rep(src, [[K.NebulaInst = v147:Add(_kInstN)
else
warn("[Kicia] Nebula Counter failed to start: " .. tostring(_kInstN))
end]],
    [[K.NebulaInst = v147:Add(_kInstN)
else
warn("[Kicia] Nebula Counter failed to start: " .. tostring(_kInstN))
end
do
local _kOkH, _kInstH = pcall(function() return tbl17.hscore().new() end)
if _kOkH and _kInstH then
K.HyperSlideInst = v147:Add(_kInstH)
else
warn("[Kicia] HyperSlide failed to start: " .. tostring(_kInstH))
end
end]],
    "hyperslide-instance")
src = rep(src, "if K.NebulaInst then K.NebulaInst:Update(arg2) end",
    "if K.NebulaInst then K.NebulaInst:Update(arg2) end\nif K.HyperSlideInst then K.HyperSlideInst:Update(arg2) end\nif K.ElisiumRageInst then K.ElisiumRageInst:Update(arg2) end\nif K.FrieRageInst then K.FrieRageInst:Update(arg2) end\nif K.AuroraRageInst then K.AuroraRageInst:Update(arg2) end",
    "hyperslide-heartbeat")
src = rep(src, [[frame.Active = true
frame.Visible = false
v125:Bind(frame, "BackgroundColor3", "Background")
frame.Parent = parent]],
    [==[frame.Active = true
frame.Visible = false
v125:Bind(frame, "BackgroundColor3", "Background")
frame.Parent = parent
do
local bgImg = Instance.new("ImageLabel")
bgImg.Name = "MewBackground"
bgImg.BackgroundTransparency = 1
bgImg.ImageTransparency = 0.15
bgImg.ImageColor3 = Color3.new(1, 1, 1)
bgImg.ScaleType = Enum.ScaleType.Stretch
bgImg.Size = UDim2.fromScale(1, 1)
bgImg.ZIndex = 0
bgImg.Active = false
local bgCorner = Instance.new("UICorner")
bgCorner.CornerRadius = UDim.new(0, 6)
bgCorner.Parent = bgImg
local shade = Instance.new("UIGradient")
shade.Rotation = 90
shade.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.05),
NumberSequenceKeypoint.new(1, 0.3),
})
shade.Parent = bgImg
bgImg.Parent = frame
task.spawn(function()
local function say(msg)
print("[MEW] " .. msg)
pcall(function() tbl17.aB().get():Notify("[MEW] " .. tostring(msg)) end)
end
local gca = getcustomasset or getsynasset
if not (gca and writefile) then
bgImg.Image = "rbxthumb://type=Asset&id=5426323271&w=420&h=420"
say("no custom asset api, fallback cat")
return
end
local data = nil
local ok, err = pcall(function()
local b64 = [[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]]
local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local map = {}
for i = 1, 64 do map[alphabet:byte(i)] = i - 1 end
local out = buffer.create(#b64 * 3 // 4 + 3)
local n = 0
for i = 1, #b64, 4 do
local a, b, c, d = b64:byte(i, i + 3)
local vc, vd = map[c], map[d]
if a == nil or map[a] == nil then break end
local comb = map[a] * 262144 + (map[b] or 0) * 4096 + (vc or 0) * 64 + (vd or 0)
buffer.writeu8(out, n, bit32.band(bit32.rshift(comb, 16), 255))
n = n + 1
if vc then buffer.writeu8(out, n, bit32.band(bit32.rshift(comb, 8), 255)) n = n + 1 end
if vd then buffer.writeu8(out, n, bit32.band(comb, 255)) n = n + 1 end
end
data = buffer.readstring(out, 0, n)
end)
if not ok or not data then
say("bg decode failed: " .. tostring(err))
return
end
pcall(function() writefile("mew_bg.jpeg", data) end)
pcall(function() writefile("kiciarebuild/cache/mew_bg.jpeg", data) end)
local tried = 0
local function try(path)
tried = tried + 1
bgImg.Image = gca(path)
local status = "error"
pcall(function()
game:GetService("ContentProvider"):PreloadAsync({ bgImg }, function(_, st) status = tostring(st) end)
end)
say("bg try " .. tried .. " (" .. path .. "): " .. status)
return status:find("Success") ~= nil
end
local loaded = false
pcall(function() loaded = try("mew_bg.jpeg") end)
if not loaded then
task.wait(0.5)
pcall(function() loaded = try("kiciarebuild/cache/mew_bg.jpeg") end)
end
if not loaded then
bgImg.Image = "rbxthumb://type=Asset&id=5426323271&w=420&h=420"
say("delta blocked custom bg, fallback cat")
end
end)
end]==],
    "mew-background")
src = rep(src, [[imageLabel.BorderSizePixel = v86[186]
if image ~= nil and image == K.LithiumLogo then
imageLabel.ImageColor3 = Color3.new(1, 1, 1)
imageLabel.ScaleType = Enum.ScaleType.Fit
else
arg3:Bind(imageLabel, v86[156], "Accent")
end
imageLabel.Parent = frame2]],
    [[imageLabel.BorderSizePixel = v86[186]
if image ~= nil and image == K.LithiumLogo then
imageLabel.ImageColor3 = Color3.new(1, 1, 1)
imageLabel.ScaleType = Enum.ScaleType.Fit
else
arg3:Bind(imageLabel, v86[156], "Accent")
end
imageLabel.Image = ""
local mew = Instance.new("TextLabel")
mew.Name = "MEWLogo"
mew.BackgroundTransparency = 1
mew.AnchorPoint = Vector2.new(0.5, 0.5)
mew.Position = UDim2.fromScale(0.5, 0.5)
mew.Size = UDim2.fromScale(1.5, 0.8)
mew.Font = Enum.Font.Creepster
mew.Text = "MEW"
mew.TextScaled = true
mew.TextColor3 = Color3.fromRGB(205, 40, 85)
local mewStroke = Instance.new("UIStroke")
mewStroke.Color = Color3.fromRGB(20, 4, 12)
mewStroke.Thickness = 1.5
mewStroke.Parent = mew
mew.Parent = imageLabel
imageLabel.Parent = frame2]],
    "mew-logo")
src = rep(src, [[_uiOk = _n >= 2
end
if _spawnedOk and _uiOk then break end
task.wait(1)
end]],
    [[_uiOk = _n >= 2
end
local _lsGone = true
do
local _pgL = _lp:FindFirstChild("PlayerGui")
local _lsL = _pgL and _pgL:FindFirstChild("LoadingScreen")
_lsGone = _lsL == nil or _lsL.Enabled ~= true
end
if _spawnedOk and _uiOk and _lsGone then break end
task.wait(1)
end]],
    "loading-gate")
src = rep(src, 't:AddSettingsTab();t:SetVisible(not(l.GeneralStateData.SilentLoad==true),true);end;end',
    't:AddSettingsTab();t:SetVisible(not(l.GeneralStateData.SilentLoad==true),true);if l.GeneralStateData~=nil and l.GeneralStateData.AutoLoad==true and type(l.GeneralStateData.AutoLoadConfigName)=="string" and l.GeneralStateData.AutoLoadConfigName~="" then task.delay(5,function() pcall(function() t:GetPersistence():LoadFromFile(l.GeneralStateData.AutoLoadConfigName) end) end) end;end;end',
    "autoload-reapply")
local fn, err = loadstring(src)
if not fn then
    error("[Kicia loader] patched source failed to compile: " .. tostring(err))
end
print("[Kicia loader] all patches processed, running")
local ok, err = pcall(fn)
if not ok then
warn("[Kicia loader] boot error: " .. tostring(err))
pcall(function()
local pg = Instance.new("ScreenGui")
pg.Name = "KiciaBootError"
pg.ResetOnSpawn = false
pg.DisplayOrder = 9999
pg.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local tl = Instance.new("TextLabel")
tl.Size = UDim2.new(0.85, 0, 0.1, 0)
tl.Position = UDim2.new(0.075, 0, 0.03, 0)
tl.BackgroundColor3 = Color3.new(0, 0, 0)
tl.BackgroundTransparency = 0.2
tl.TextColor3 = Color3.new(1, 0.3, 0.3)
tl.Font = Enum.Font.Code
tl.TextScaled = true
tl.Text = "KICIA BOOT ERROR: " .. tostring(err):sub(1, 220)
tl.Parent = pg
end)
end
