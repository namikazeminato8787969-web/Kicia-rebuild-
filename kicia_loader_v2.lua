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
    [[Stability=0.15,ShootFrames=1,PrioritizeHackers=false,ElisiumRage={ AttackMode = "gun", PriorityWeapon = "primary", SwapWeaponOnEmpty = false, SwapWhen = "ammo reserve", AutoCrouch = false, SafeMethod = "none", UndergroundDepth = 10, VoidSpam = { Enabled = false, HideSeconds = 0.69, AttackSeconds = 0 }, AutoHeal = true, FFASmartTargeting = false, FFALowestHealth = true, FFAClosest = false, Status = true },]],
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
local function P(...) local t = { "Ragebot", "ElisiumRage" } for i = 1, select("#", ...) do t[#t+1] = select(i, ...) end return t end
local u = grid:AddSection({ Title = "Elisium Rage", Side = "left" })
u:AddToggle({ Label = "Enable Elisium Rage", Config = P("Enabled") })
u:AddDropdown({ Label = "Attack Mode", Options = { "gun", "melee" }, Labels = { gun = "Gun", melee = "Melee" }, Config = P("AttackMode") })
u:AddDropdown({ Label = "Priority Weapon", Options = { "primary", "secondary" }, Labels = { primary = "Primary", secondary = "Secondary" }, Config = P("PriorityWeapon") })
u:AddToggle({ Label = "Swap Weapon On Empty", Config = P("SwapWeaponOnEmpty") })
u:AddDropdown({ Label = "Swap When", Options = { "ammo reserve", "ammo" }, Labels = { ["ammo reserve"] = "Ammo + Reserve", ammo = "Ammo" }, Config = P("SwapWhen") })
u:AddToggle({ Label = "Auto Crouch", Config = P("AutoCrouch") })
u:AddDropdown({ Label = "Safe Method", Options = { "none", "random pos", "underground", "void" }, Labels = { none = "None", ["random pos"] = "Random Pos", underground = "Underground", void = "Void" }, Config = P("SafeMethod") })
u:AddSlider({ Label = "Underground Depth", Min = 5, Max = 14, Step = 1, Config = P("UndergroundDepth") })
u:AddToggle({ Label = "Void Spam", Config = P("VoidSpam", "Enabled") })
u:AddSlider({ Label = "Void Hide (s)", Min = 0.05, Max = 5, Step = 0.01, Config = P("VoidSpam", "HideSeconds") })
u:AddSlider({ Label = "Void Attack (s)", Min = 0, Max = 2, Step = 0.01, Config = P("VoidSpam", "AttackSeconds") })
u:AddToggle({ Label = "Auto Heal (Medkit < 60 HP)", Config = P("AutoHeal") })
u:AddToggle({ Label = "FFA Smart Targeting", Config = P("FFASmartTargeting") })
u:AddToggle({ Label = "FFA: Lowest Health", Config = P("FFALowestHealth") })
u:AddToggle({ Label = "FFA: Closest Proximity", Config = P("FFAClosest") })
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
local Players = cloneref(game:GetService("Players"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local RunService = cloneref(game:GetService("RunService"))
local HttpService = cloneref(game:GetService("HttpService"))
local Workspace = cloneref(game:GetService("Workspace"))
local player = Players.LocalPlayer
local gti, sti, shp = getthreadidentity, setthreadidentity, sethiddenproperty
local function cfg(n) local r = store.Data.Ragebot local c = r and r.ElisiumRage return c and c[n] end
local function elOn()
local r = store.Data.Ragebot
local e = r and r.ElisiumRage
if not e or not e.Enabled then return false end
return true
end
local function newVoidCF() return CFrame.new(math.random(67108864, 134217728), 0, math.random(67108864, 134217728)) end
local glueCF = CFrame.new(math.random(-100000, -10000), 100000, math.random(-100000, 10000))
local function asIdentity(n, fn, ...)
local old = gti and gti()
if sti then pcall(sti, n) end
local ok, a, b = pcall(fn, ...)
if sti and old then pcall(sti, old) end
return ok, a, b
end
-- desync: client keeps oldPos, server sees pos (restored on render step, applied on heartbeat)
local desyncC = {}
desyncC.__index = desyncC
desyncC.new = function(root)
local o = setmetatable({ rootPart = root, id = HttpService:GenerateGUID(false), oldPos = root.CFrame, pos = nil }, desyncC)
RunService:BindToRenderStep(o.id, Enum.RenderPriority.First.Value, function() o:Step() end)
return o
end
desyncC.Step = function(arg)
local oldPos = arg.oldPos
if oldPos ~= nil then
if arg.rootPart.Parent then arg.rootPart.CFrame = oldPos end
arg.oldPos = nil
end
end
desyncC.SetServer = function(arg, pos) arg.pos = pos end
desyncC.GetClient = function(arg) return arg.oldPos or arg.rootPart.CFrame end
desyncC.Beat = function(arg)
local pos = arg.pos
if pos ~= nil and arg.rootPart.Parent then
if arg.oldPos == nil then arg.oldPos = arg.rootPart.CFrame end
arg.rootPart.CFrame = pos
end
end
desyncC.Destroy = function(arg)
pcall(function() RunService:UnbindFromRenderStep(arg.id) end)
if arg.oldPos ~= nil and arg.rootPart.Parent then
pcall(function() arg.rootPart.CFrame = arg.oldPos end)
arg.oldPos = nil
end
end
-- glue: redirect the target hitbox head onto the far anchor point
local glueC = {}
glueC.__index = glueC
glueC.new = function() return setmetatable({ gluedParts = {}, bindings = {} }, glueC) end
glueC.Setup = function(arg, part)
local g = arg.gluedParts[part]
if g then g.count = g.count + 1 return end
local weld = part:FindFirstChildOfClass("WeldConstraint")
local part1 = nil
if weld then
part1 = weld.Part1
if part1 then weld.Part1 = nil end
part.Anchored = true
end
arg.gluedParts[part] = { count = 1, weld = weld, real = part1 }
end
glueC.Release = function(arg, part)
local g = arg.gluedParts[part]
if not g then return end
g.count = g.count - 1
if g.count > 0 then return end
if g.weld and g.real then
g.weld.Part1 = g.real
g.real.Anchored = false
end
arg.gluedParts[part] = nil
end
glueC.Connect = function(arg, root, head)
asIdentity(8, shp, root, "PhysicsRepRootPart", head)
local prev = arg.bindings[root]
if prev ~= head then
if prev then arg:Release(prev) end
arg:Setup(head)
arg.bindings[root] = head
end
head.CFrame = CFrame.new(glueCF.Position)
return glueCF
end
glueC.Free = function(arg, root)
local head = arg.bindings[root]
if not head then return end
arg.bindings[root] = nil
arg:Release(head)
asIdentity(8, shp, root, "PhysicsRepRootPart", nil)
end
glueC.Destroy = function(arg)
for _, g in next, arg.gluedParts do
if g.weld and g.real then
pcall(function() g.weld.Part1 = g.real g.real.Anchored = false end)
end
end
table.clear(arg.gluedParts)
table.clear(arg.bindings)
end
local index2 = {}
index2.__index = index2
index2.new = function()
local hud = Instance.new("ScreenGui")
hud.Name = "ElisiumRageHUD"
hud.ResetOnSpawn = false
hud.DisplayOrder = 95
hud.Parent = K.hudParent()
local lbl = Instance.new("TextLabel")
lbl.AnchorPoint = Vector2.new(0.5, 0)
lbl.Position = UDim2.new(0.5, 0, 0, 128)
lbl.Size = UDim2.fromOffset(340, 20)
lbl.BackgroundTransparency = 0.5
lbl.BackgroundColor3 = Color3.new(0, 0, 0)
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.Font = Enum.Font.Code
lbl.TextSize = 13
lbl.Text = "Elisium Rage: off"
lbl.Visible = false
lbl.Parent = hud
local obj = setmetatable({
_gui = hud, _hud = lbl, _modules = nil, _useItem = nil, _updateState = nil,
reload_anims = { "EmptyReload", "EmptyReloadStart", "EmptyReloadSegment", "EmptyReloadFinish", "Reload" },
desync = nil, glue = glueC.new(), rootPart = nil, timer = tick(), last_fire = 0, wasReloading = false, glued = nil,
safeMethod = nil, safePosition = nil, safeRetryAt = 0, randomSafeUntil = 0, randomSafeCF = nil,
currentTargetPlayer = nil, previousTargetPlayer = nil, targetEnvironment = nil, targetPolicy = nil,
voidPhase = nil, voidPhaseEndsAt = 0, voidCF = nil, hitboxWindowUntil = -1, attackCooldown = -1, healingActive = false,
swap = { SwapSlot = nil, SwapEntity = nil, SwapPriority = nil, PendingEquipSlot = nil, PendingEquipAt = 0, SwapLocked = false, SwapLockUntil = 0 },
}, index2)
obj._conn = RunService.Heartbeat:Connect(function() obj:Tick() end)
return obj
end
index2.hookmodules = function(arg)
if arg._modules then return true end
local ok1, fighter = pcall(function() return require(player.PlayerScripts.Controllers.FighterController) end)
local ok2, enums = pcall(function() return require(ReplicatedStorage.Modules.EnumLibrary) end)
if not (ok1 and ok2) then return false end
local ok3, utility = pcall(function() return require(ReplicatedStorage.Modules.Utility) end)
arg._modules = { fighter = fighter, enums = enums, utility = utility }
do
local _rem = ReplicatedStorage:FindFirstChild("Remotes")
local _repl = _rem and _rem:FindFirstChild("Replication")
local _fig = _repl and _repl:FindFirstChild("Fighter")
local _uif = _fig and _fig:FindFirstChild("UseItem")
local _usf = _fig and _fig:FindFirstChild("UpdateState")
arg._useItem = _uif or ReplicatedStorage:FindFirstChild("UseItem", true)
arg._updateState = _usf or ReplicatedStorage:FindFirstChild("UpdateState", true)
end
return arg._useItem ~= nil
end
index2.setStatus = function(arg, status, target)
if cfg("Status") == false then return end
arg._hud.Text = ("Elisium Rage: %s | %s"):format(status, target or "none")
end
-- weapon helpers
index2.itemBySlot = function(arg, fighter, slot)
for _, it in next, fighter.Items do
if it and (it:Get("ItemIndex") or it.Data and it.Data.ItemIndex) == slot then return it end
end
return nil
end
index2.ammo = function(arg, item)
if not item then return 0, 0 end
return item:Get("Ammo") or 0, item:Get("AmmoReserve") or 0
end
index2.resetSwap = function(arg)
local s = arg.swap
s.SwapSlot, s.SwapEntity, s.SwapPriority, s.PendingEquipSlot = nil, nil, nil, nil
s.PendingEquipAt, s.SwapLocked, s.SwapLockUntil = 0, false, 0
end
index2.reloadWeapon = function(arg, item)
local vm = item and item.ViewModel
if not vm or vm:IsAnimationPlaying("Reload") then return end
local ok, err = asIdentity(2, item.Input, item, "StartReloading")
if not ok then warn(err) end
end
index2.equipWeapon = function(arg, fighter, slot)
local s = arg.swap
local now = os.clock()
if s.PendingEquipSlot == slot and now - s.PendingEquipAt < 0.35 then return end
s.PendingEquipSlot = slot
s.PendingEquipAt = now
fighter:EquipItem(slot)
end
index2.desiredSlot = function(arg, fighter)
local s = arg.swap
local priority = cfg("PriorityWeapon") == "secondary" and 2 or 1
local other = priority == 1 and 2 or 1
local entity = fighter.Entity
if s.SwapEntity ~= entity or s.SwapPriority ~= priority then
s.SwapEntity, s.SwapPriority, s.SwapSlot = entity, priority, priority
s.PendingEquipSlot, s.PendingEquipAt, s.SwapLocked, s.SwapLockUntil = nil, 0, false, 0
end
local itA, itB = arg:itemBySlot(fighter, priority), arg:itemBySlot(fighter, other)
local ammoA, resA = arg:ammo(itA)
local ammoB, resB = arg:ammo(itB)
if ammoA <= 0 and resA <= 0 and ammoB <= 0 and resB <= 0 then
s.SwapSlot, s.SwapLocked, s.SwapLockUntil = priority, false, 0
return 3
end
if cfg("SwapWhen") ~= "ammo reserve" then
local cur = s.SwapSlot == other and other or priority
local isPri = cur == priority
other = isPri and other or priority
local curItem = isPri and itA or itB
local curAmmo = isPri and ammoA or ammoB
local curRes = isPri and resA or resB
local altAmmo = isPri and ammoB or ammoA
local altRes = isPri and resB or resA
if s.SwapLocked then
if curAmmo <= 0 and curRes > 0 then arg:reloadWeapon(curItem) return cur end
s.SwapLocked = false
end
if curAmmo > 0 then
if not isPri and ammoA > 0 and tick() >= (s.SwapLockUntil or 0) then
s.SwapSlot = priority
s.SwapLockUntil = tick() + 0.5
return priority
end
return cur
end
if tick() < (s.SwapLockUntil or 0) then return cur end
if altAmmo > 0 then
s.SwapSlot, s.SwapLocked, s.SwapLockUntil = other, false, tick() + 0.5
return other
end
if altRes > 0 then
s.SwapSlot, s.SwapLocked, s.SwapLockUntil = other, true, tick() + 0.5
return other
end
if curRes > 0 then
s.SwapLocked = true
arg:reloadWeapon(curItem)
return cur
end
return cur
end
s.SwapLocked = false
if ammoA > 0 or resA > 0 then
s.SwapSlot = priority
if ammoA <= 0 then arg:reloadWeapon(itA) end
return priority
end
s.SwapSlot = other
if ammoB <= 0 then arg:reloadWeapon(itB) end
return other
end
-- safe positions
index2.ResetVoid = function(arg)
arg.voidPhase, arg.voidPhaseEndsAt, arg.voidCF = nil, 0, nil
end
index2.UpdateVoid = function(arg, now)
local vs = cfg("VoidSpam")
if type(vs) ~= "table" or not vs.Enabled then arg:ResetVoid() return false end
local hide = math.clamp(tonumber(vs.HideSeconds) or 0.69, 0.05, 5)
local atk = math.clamp(tonumber(vs.AttackSeconds) or 0.01, 0.01, 2)
if not arg.voidPhase then
arg.voidPhase = "hide"
arg.voidPhaseEndsAt = now + hide
arg.voidCF = newVoidCF()
elseif now >= arg.voidPhaseEndsAt then
if arg.voidPhase == "hide" then
arg.voidPhase = "attack"
arg.voidPhaseEndsAt = now + atk
else
arg.voidPhase = "hide"
arg.voidPhaseEndsAt = now + hide
arg.voidCF = newVoidCF()
end
end
return arg.voidPhase == "hide"
end
index2.ClearSafe = function(arg)
arg.safeMethod, arg.safePosition, arg.safeRetryAt = nil, nil, 0
if arg.undergroundParams then arg.undergroundParams.FilterDescendantsInstances = {} end
end
index2.GetUnderground = function(arg)
local now = os.clock()
if arg.safeMethod == "underground" and arg.safePosition and now < arg.safeRetryAt then return arg.safePosition end
local client = arg.desync:GetClient()
local position = client.Position
local depth = math.clamp(tonumber(cfg("UndergroundDepth")) or 10, 5, 14)
local params = arg.undergroundParams
if not params then
params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true
params.RespectCanCollide = true
arg.undergroundParams = params
end
params.FilterDescendantsInstances = { player.Character, Workspace.CurrentCamera }
local hit = Workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, -512, 0), params)
arg.safeRetryAt = now + 0.25
if not hit then return nil end
local y = hit.Position.Y - depth
local floorY = Workspace.FallenPartsDestroyHeight + 10
if floorY == floorY then y = math.max(y, floorY) end
if y > hit.Position.Y - 5 then return nil end
return client + Vector3.new(0, y - position.Y, 0)
end
index2.SetSafe = function(arg, method)
arg:ReleaseGlue()
if method == "none" or method == nil then arg:ClearSafe() return end
if not arg.desync then return end
local vs = cfg("VoidSpam")
if type(vs) == "table" and vs.Enabled and arg.voidPhase == "hide" then
local cf = arg.voidCF or newVoidCF()
arg.safeMethod, arg.safePosition, arg.safeRetryAt = "void spam", cf, 0
arg.desync:SetServer(cf)
return
end
if method == "underground" then
local cf = arg:GetUnderground()
if cf then
arg.safeMethod, arg.safePosition = method, cf
arg.desync:SetServer(cf)
return
end
end
if method == "random pos" then
local now = os.clock()
if not arg.randomSafeCF or now >= arg.randomSafeUntil then
arg.randomSafeCF = newVoidCF()
arg.randomSafeUntil = now + 0.5
end
arg.safeMethod, arg.safePosition = method, arg.randomSafeCF
arg.desync:SetServer(arg.randomSafeCF)
return
end
arg.safeMethod, arg.safePosition, arg.safeRetryAt = "void", nil, 0
arg.desync:SetServer(newVoidCF())
end
-- attack payloads
index2._enc = function(arg, cf)
local u = arg._modules.utility
if u and type(u) == "table" and u.EncodeCFrame then
local ok, r = pcall(u.EncodeCFrame, u, cf)
if ok and r ~= nil then return r end
end
return cf
end
index2._predict = function(arg, part, origin)
local pos = part.Position
pcall(function()
local vel = part.AssemblyLinearVelocity
if vel and vel.Magnitude > 1 then
local dist = (pos - origin).Magnitude
pos = pos + vel * (dist / 3000) * 1.1
end
end)
return pos
end
index2.FireGun = function(arg, target, item, objId, above)
local head = target.hitboxHead
local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local shootPos = root and root.Position or Vector3.zero
local targetPos = arg:_predict(head, shootPos)
local aim = CFrame.new(shootPos, targetPos)
local enums = arg._modules.enums
if cfg("AutoCrouch") and arg._updateState then arg._updateState:FireServer(enums:ToEnum("IsCrouching"), true, nil) end
local data = {
[utf8.char(1)] = {
[utf8.char(0)] = arg:_enc(aim),
[utf8.char(1)] = arg:_enc(aim),
[utf8.char(2)] = head,
[utf8.char(3)] = arg:_enc(CFrame.new(0.43, 0.25, 0.42)),
},
}
for _ = 1, 2 do
arg._useItem:FireServer(objId, enums:ToEnum("StartShooting"), data, nil)
end
if not tbl17._kElShotWarned or os.clock() - tbl17._kElShotWarned > 5 then
tbl17._kElShotWarned = os.clock()
print("[Elisium] shot -> " .. tostring(target.player and target.player.Name or "?") .. " from " .. tostring(shootPos))
end
end
index2.FireMelee = function(arg, target, item, objId, above)
local _, ry, rz = target.rootPart.CFrame:ToOrientation()
local n = above and -1.5707963267948966 or 1.5707963267948966
local a = { [utf8.char(0)] = -9e37, [utf8.char(1)] = 0, [utf8.char(2)] = 0, [utf8.char(3)] = n, [utf8.char(4)] = ry, [utf8.char(5)] = rz }
local head = target.hitboxHead
local packet = {
[utf8.char(0)] = a,
[utf8.char(1)] = head,
[utf8.char(2)] = head,
[utf8.char(3)] = { [utf8.char(0)] = 0, [utf8.char(1)] = 1, [utf8.char(2)] = 0, [utf8.char(3)] = 0, [utf8.char(4)] = 0, [utf8.char(5)] = 0 },
}
local enums = arg._modules.enums
local now = os.clock()
local crouch = cfg("AutoCrouch") and arg._updateState
local isKnife = item.Name == "Knife" or (item.Info and item.Info.Type == "Melee")
if now < arg.hitboxWindowUntil and isKnife then
if crouch then arg._updateState:FireServer(enums:ToEnum("IsCrouching"), true, nil) end
arg._useItem:FireServer(objId, enums:ToEnum("StartAiming"), { [utf8.char(1)] = packet, [utf8.char(2)] = enums:ToEnum("HeavyAttack1") }, nil)
return
end
if now < arg.attackCooldown then return end
if isKnife then
arg.hitboxWindowUntil = now + 0.625
arg.attackCooldown = now + 1.25
if crouch then arg._updateState:FireServer(enums:ToEnum("IsCrouching"), true, nil) end
arg._useItem:FireServer(objId, enums:ToEnum("StartAiming"), { [utf8.char(1)] = packet, [utf8.char(2)] = enums:ToEnum("HeavyAttack1") }, nil)
else
if crouch then arg._updateState:FireServer(enums:ToEnum("IsCrouching"), true, nil) end
arg._useItem:FireServer(objId, enums:ToEnum("StartShooting"), { [utf8.char(1)] = packet }, nil)
end
end
-- state queries
index2.IsAbove = function(arg, fighter)
local item = fighter and fighter.EquippedItem
if item then
local ok, result = pcall(function()
if item.Name == "Riot Shield" then
local d = math.deg(fighter:GetCameraRotation().X)
if d > 22 and d < 91 then return false end
return true
end
for _, it in next, fighter.Items do
if it.Name == "Riot Shield" then
local d = math.deg(fighter:GetCameraRotation().X)
if d > 315 and d < 360 or d > 0 and d < 91 then return true end
return false
end
end
return nil
end)
if ok and result ~= nil then return result end
end
return nil
end
index2.TargetHasKnife = function(arg, fighter)
local item = fighter and fighter.EquippedItem
if not item then return false end
local ok, r = pcall(function() return item.Name == "Knife" end)
return ok and r == true
end
index2.IsKatanaDeflecting = function(arg, item)
if item and item.Name == "Katana" then
local now = tick()
return item._attack_cooldown > now and item._deflect_cooldown > now and item._deflect_hash % 2 == 1
end
return false
end
index2.IsMatchActive = function(arg)
local lf = arg._modules.fighter.LocalFighter
local char = player.Character
if not lf or not char or lf:Get("IsInDuel") ~= true or not lf:IsActive() then return false end
local env = player:GetAttribute("EnvironmentID") or lf:Get("EnvironmentID")
local cenv = char:GetAttribute("EnvironmentID")
if env == nil then return false end
if cenv ~= nil and cenv ~= env then return false end
return true
end
index2.IsEnemy = function(arg, plr, fighter)
if not plr or plr == player or not fighter then return false end
if not arg:IsMatchActive() then return false end
local lf = arg._modules.fighter.LocalFighter
if not lf or lf:Get("IsInDuel") ~= true or fighter:Get("IsInDuel") ~= true then return false end
local env = player:GetAttribute("EnvironmentID") or lf:Get("EnvironmentID")
local penv = plr:GetAttribute("EnvironmentID") or fighter:Get("EnvironmentID")
if not env or penv ~= env then return false end
local cenv = plr.Character and plr.Character:GetAttribute("EnvironmentID")
if cenv ~= nil and cenv ~= env then return false end
local myTeam = player:GetAttribute("TeamID") or lf:Get("TeamID")
local theirTeam = plr:GetAttribute("TeamID") or fighter:Get("TeamID")
return lf:Get("TeamkillEnabled") == true or myTeam == nil or theirTeam == nil or theirTeam ~= myTeam
end
index2.IsReloading = function(arg, fighter)
local item = (fighter or arg._modules.fighter.LocalFighter).EquippedItem
if not item then return false end
local vm = item.ViewModel
if not vm then return false end
for _, a in next, arg.reload_anims do
if vm:IsAnimationPlaying(a) then return true end
end
return false
end
index2.IsFreeForAll = function(arg)
local lf = arg._modules.fighter.LocalFighter
return lf ~= nil and lf:Get("TeamkillEnabled") == true
end
index2.GetEnemies = function(arg)
local list = {}
for _, f in next, arg._modules.fighter.Objects do
local plr, entity = f.Player, f.Entity
local model = entity and entity.Model
if model and arg:IsEnemy(plr, f) then
local head = model:FindFirstChild("HitboxHead") or model:FindFirstChild("Head")
local root = model:FindFirstChild("HumanoidRootPart")
if head and root then
local hum = model:FindFirstChildOfClass("Humanoid")
local data = entity and entity.Data
list[#list + 1] = {
player = plr, model = model, hitboxHead = head, rootPart = root, fighter = f,
alive = hum and hum.Health > 0 or false, health = hum and hum.Health or math.huge,
invincible = data and data.IsInvincible == true or false,
}
end
end
end
return list
end
index2.ResetTarget = function(arg)
arg.currentTargetPlayer, arg.previousTargetPlayer, arg.targetEnvironment, arg.targetPolicy = nil, nil, nil, nil
end
index2.GetTarget = function(arg)
local lf = arg._modules.fighter.LocalFighter
local env = player:GetAttribute("EnvironmentID") or lf and lf:Get("EnvironmentID")
local byHealth = cfg("FFALowestHealth") == true
local byDist = cfg("FFAClosest") == true
local smart = cfg("FFASmartTargeting") == true and arg:IsFreeForAll() and (byHealth or byDist)
local policy = smart and ((byHealth and "health" or "") .. (byDist and "+proximity" or "")) or "cycle"
if arg.targetEnvironment ~= env then
arg:ResetTarget()
arg.targetEnvironment = env
end
if arg.targetPolicy ~= policy then
arg.currentTargetPlayer, arg.previousTargetPlayer = nil, nil
arg.targetPolicy = policy
end
local list = {}
local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
for _, e in ipairs(arg:GetEnemies()) do
if e.alive and not e.invincible and not arg:IsKatanaDeflecting(e.fighter and e.fighter.EquippedItem) then
e.distance = myRoot and (e.rootPart.Position - myRoot.Position).Magnitude or math.huge
list[#list + 1] = e
end
end
table.sort(list, function(a, b)
if smart then
if byHealth and a.health ~= b.health then return a.health < b.health end
if byDist and a.distance ~= b.distance then return a.distance < b.distance end
end
return a.player.UserId < b.player.UserId
end)
if arg.currentTargetPlayer then
for _, e in ipairs(list) do
if e.player == arg.currentTargetPlayer then return e end
end
arg.previousTargetPlayer = arg.currentTargetPlayer
arg.currentTargetPlayer = nil
end
local pick
if smart then
pick = list[1]
else
for _, e in ipairs(list) do
if e.player ~= arg.previousTargetPlayer then pick = e break end
end
end
pick = pick or list[1]
if pick then arg.currentTargetPlayer = pick.player end
return pick
end
index2.ReleaseGlue = function(arg)
if arg.glued then
pcall(arg.glue.Free, arg.glue, arg.glued)
arg.glued = nil
end
end
index2.Sync = function(arg)
if arg.desync then
arg.desync:Destroy()
arg.desync = nil
end
arg:ClearSafe()
arg.rootPart = nil
arg.hitboxWindowUntil = -1
arg.attackCooldown = -1
end
index2.findMedkit = function(arg, fighter)
for _, it in next, fighter.Items do
if it:Get("ItemIndex") == 4 and (it.Name == "Medkit" or it:Get("ItemName") == "Medkit") then return it end
end
return nil
end
index2.Logic = function(arg)
if not elOn() then
arg._hud.Visible = false
arg:ResetVoid()
arg:resetSwap()
arg:ReleaseGlue()
arg:Sync()
arg:ResetTarget()
arg.healingActive = false
return
end
arg._hud.Visible = cfg("Status") ~= false
if not arg:hookmodules() then
arg:setStatus("modules unavailable")
return
end
local fighterC = arg._modules.fighter
local enums = arg._modules.enums
if not arg:IsMatchActive() then
arg:ResetVoid() arg:resetSwap() arg:ReleaseGlue() arg:Sync() arg:ResetTarget()
arg:setStatus("lobby...")
return
end
local char = player.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = hrp and char:FindFirstChildOfClass("Humanoid")
if not hrp or not hum or hum.Health <= 0 then
arg:ResetVoid() arg:resetSwap() arg:ReleaseGlue() arg:Sync()
arg:setStatus("idle...")
return
end
if arg.rootPart ~= hrp then
arg:ReleaseGlue() arg:Sync() arg:ResetVoid()
arg.rootPart = hrp
arg.desync = desyncC.new(hrp)
end
local safeMethod = cfg("SafeMethod")
local voidHiding = arg:UpdateVoid(os.clock())
local target = arg:GetTarget()
local targetItem = target and target.fighter and target.fighter.EquippedItem
local tname = target and target.player and target.player.Name or "enemy"
if not target or (targetItem and arg:IsKatanaDeflecting(targetItem)) then
arg:SetSafe(safeMethod)
arg:setStatus("no target...")
return
end
local lf = fighterC.LocalFighter
if cfg("AutoHeal") ~= false and lf then
if arg.healingActive then
local kit = arg:findMedkit(lf)
if not kit or hum.Health > 60 then
arg.healingActive = false
arg:ClearSafe()
else
arg:SetSafe(safeMethod)
if lf.EquippedItem ~= kit then
lf:EquipItem(4)
arg:setStatus("healing...")
return
end
if tick() > kit._use_cooldown and not kit._is_using then
asIdentity(2, kit.Input, kit, "StartShooting")
end
arg:setStatus("healing...")
return
end
end
if hum.Health < 60 and not arg.healingActive then
local kit = arg:findMedkit(lf)
if kit and tick() > kit._use_cooldown and not kit._is_using then arg.healingActive = true end
end
end
local lf2 = fighterC.LocalFighter
local item = lf2 and lf2.EquippedItem
if not lf2 or not lf2:IsActive() then
arg:resetSwap()
arg:SetSafe(safeMethod)
arg:setStatus("no weapon...", tname)
return
end
local attackMode = cfg("AttackMode") or "gun"
local itemIndex = item and item:Get("ItemIndex") or -1
if attackMode == "melee" then
arg:resetSwap()
local meleeIdx = 3
if itemIndex ~= meleeIdx then
local found = nil
pcall(function()
for _, it in next, lf2.Items do
if it and it.Info and it.Info.Type == "Melee" and (it:Get("ItemIndex") or -1) ~= -1 then
found = it:Get("ItemIndex")
break
end
end
end)
if found then meleeIdx = found end
end
if itemIndex ~= meleeIdx then
arg:SetSafe(safeMethod)
lf2:EquipItem(meleeIdx)
arg:setStatus("swapping...", tname)
return
end
else
local slot
if cfg("SwapWeaponOnEmpty") then
slot = arg:desiredSlot(lf2)
else
arg:resetSwap()
slot = cfg("PriorityWeapon") == "secondary" and 2 or 1
end
if itemIndex ~= slot then
arg:SetSafe(safeMethod)
arg:equipWeapon(lf2, slot)
arg:setStatus("swapping...", tname)
return
end
if slot == 3 then attackMode = "melee" end
end
if arg:IsReloading(lf2) then
arg.wasReloading = true
arg.timer = tick() + 0.3
arg:SetSafe(safeMethod)
arg:setStatus("reloading...", tname)
return
end
if arg.wasReloading then
arg.wasReloading = false
arg.timer = tick() + 0.3
arg:SetSafe(safeMethod)
arg:setStatus("waiting...", tname)
return
end
local ammo, reserve = arg:ammo(item)
if attackMode == "gun" and ammo <= 0 then
if reserve > 0 then
arg:reloadWeapon(item)
arg.wasReloading = true
end
arg:SetSafe(safeMethod)
arg:setStatus("reloading...", tname)
return
end
if tick() < arg.timer then
arg:SetSafe(safeMethod)
arg:setStatus("waiting...", tname)
return
end
if voidHiding then
arg:SetSafe(safeMethod)
arg:setStatus("void hiding...", tname)
return
end
local above = arg:IsAbove(target.fighter) ~= false
local isMeleeAttack = attackMode == "melee" or (item and item.Info and item.Info.Type == "Melee")
if isMeleeAttack and arg.desync then
arg:ClearSafe()
arg.desync:SetServer(CFrame.new(target.hitboxHead.Position + Vector3.new(0, 2.5, 0), target.hitboxHead.Position))
else
arg:ClearSafe()
end
local now = os.clock()
if now - arg.last_fire < 0.001 then return end
arg.last_fire = now
local objId = item and item:Get("ObjectID")
if not objId then return end
local isMelee = item.Info and item.Info.Type == "Melee"
arg:setStatus(isMelee and "hitting..." or "killing...", tname)
if isMelee then
arg:FireMelee(target, item, objId, above)
else
arg:FireGun(target, item, objId, above)
end
end
index2.Tick = function(arg)
if arg.desync then arg.desync:Step() end
local ok, err = pcall(arg.Logic, arg)
if not ok then
warn("[Elisium Rage] " .. tostring(err))
pcall(arg.ReleaseGlue, arg)
end
if arg.desync then pcall(arg.desync.Beat, arg.desync) end
end
index2.Update = function(arg, dt) end
index2.Destroy = function(arg)
if arg._conn then arg._conn:Disconnect() arg._conn = nil end
pcall(arg.ReleaseGlue, arg)
pcall(arg.Sync, arg)
pcall(function() arg.glue:Destroy() end)
pcall(function() arg._gui:Destroy() end)
end
return index2
end
tbl17.elcore = function()
local c = tbl17.cache.elcore
if not c then c = { c = fn35() } tbl17.cache.elcore = c end
return c.c
end
end

do -- be]],
    "swiftnoob-modules")
src = rep(src, "if W.IsArcadeServer then  tbl17 .ie()(k);else  tbl17 .ih()(k);end;",
    [[if W.IsArcadeServer then  tbl17 .ie()(k);else  tbl17 .ih()(k);end;pcall(function() tbl17.elUI()(k);end);pcall(function() tbl17.nbUI()(k);end);]],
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
local e = r and r.ElisiumRage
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
if type(rb0) == "table" and type(rb0.ElisiumRage) ~= "table" then
pcall(function() _acbStore:Set({ "Ragebot", "ElisiumRage" }, { AttackMode = "gun", PriorityWeapon = "primary", SwapWeaponOnEmpty = false, SwapWhen = "ammo reserve", AutoCrouch = false, SafeMethod = "none", UndergroundDepth = 10, VoidSpam = { Enabled = false, HideSeconds = 0.69, AttackSeconds = 0 }, AutoHeal = true, FFASmartTargeting = false, FFALowestHealth = true, FFAClosest = false, Status = true }) end)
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
    "if K.NebulaInst then K.NebulaInst:Update(arg2) end\nif K.HyperSlideInst then K.HyperSlideInst:Update(arg2) end",
    "hyperslide-heartbeat")
src = rep(src, [[frame.AutomaticSize = Enum.AutomaticSize.XY
v119:Bind(frame, "BackgroundColor3", v86[168])
frame.Parent = parent
v118:Add(frame)]],
    [[frame.AutomaticSize = Enum.AutomaticSize.XY
v119:Bind(frame, "BackgroundColor3", v86[168])
frame.Parent = parent
v118:Add(frame)
do
local bgImg = Instance.new("ImageLabel")
bgImg.Name = "GothBackground"
bgImg.BackgroundTransparency = 1
bgImg.ImageTransparency = 0.45
bgImg.ScaleType = Enum.ScaleType.Crop
bgImg.Size = UDim2.fromScale(1, 1)
bgImg.ZIndex = 200
bgImg.Active = false
bgImg.Interactable = false
bgImg.Parent = frame
task.spawn(function()
local gca = getcustomasset or getsynasset
if gca and writefile then
local ok, err = pcall(function()
local data = game:HttpGet("https://raw.githubusercontent.com/namikazeminato8787969-web/Kicia-rebuild-/vibe/loader-v2-f8d5bf/mew_bg.jpeg?nocache=" .. tostring(math.floor(tick() * 1000)))
writefile("kiciarebuild/cache/mew_bg.jpeg", data)
bgImg.Image = gca("kiciarebuild/cache/mew_bg.jpeg")
end)
if not ok or bgImg.Image == "" then
warn("[MEW] background image failed: " .. tostring(err))
end
else
warn("[MEW] getcustomasset or writefile unavailable - no background image")
end
local CP = game:GetService("ContentProvider")
pcall(function() CP:PreloadAsync({ bgImg }) end)
end)
local bgCorner = Instance.new("UICorner")
bgCorner.CornerRadius = UDim.new(0, 6)
bgCorner.Parent = bgImg
local shade = Instance.new("UIGradient")
shade.Rotation = 90
shade.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0),
NumberSequenceKeypoint.new(1, 0.2),
})
shade.Parent = bgImg
end]],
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
fn()
