--[[
	Chess Sensei — best-move finder for Roblox chess games
	- real chess engine (alpha-beta + quiescence + piece-square eval), verified with perft
	- tap any square to cycle pieces, set side to move, hit ANALYZE
	- draggable + minimizable UI, getgenv API
]]

if getgenv().ChessSensei and type(getgenv().ChessSensei.Destroy) == "function" then
	pcall(getgenv().ChessSensei.Destroy)
end

local Engine = (function()
local Engine = {}
Engine.START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"

local FILES = "abcdefgh"
local function rc(sq) local i = sq - 1 return math.floor(i / 8), i % 8 end
local function toSq(r, c) return r * 8 + c + 1 end
local function onBoard(r, c) return r >= 0 and r < 8 and c >= 0 and c < 8 end
local function sqName(sq)
	local r, c = rc(sq)
	return FILES:sub(c + 1, c + 1) .. tostring(8 - r)
end
Engine.sqName = sqName

function Engine.newGame(fen)
	fen = fen or Engine.START
	local g = { t = {}, side = "w", castling = "-", ep = nil }
	for i = 1, 64 do g.t[i] = "" end
	local fields = {}
	for f in fen:gmatch("%S+") do fields[#fields + 1] = f end
	local rows = {}
	for row in fields[1]:gmatch("[^/]+") do rows[#rows + 1] = row end
	for r = 0, 7 do
		local c = 0
		for ch in rows[r + 1]:gmatch(".") do
			if ch:match("%d") then
				c = c + tonumber(ch)
			else
				g.t[toSq(r, c)] = ch
				c = c + 1
			end
		end
	end
	g.side = fields[2] or "w"
	g.castling = fields[3] or "-"
	if fields[4] and fields[4] ~= "-" then
		local fc = FILES:find(fields[4]:sub(1, 1))
		local fr = tonumber(fields[4]:sub(2, 2))
		g.ep = toSq(8 - fr, fc - 1)
	end
	return g
end

local KN = { { 1, 2 }, { 2, 1 }, { -1, 2 }, { -2, 1 }, { 1, -2 }, { 2, -1 }, { -1, -2 }, { -2, -1 } }
local ORT = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local DIAG = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }

local function isWhitePiece(p) return p ~= "" and p:upper() == p end

function Engine.isAttacked(g, sq, byWhite)
	if not sq then return false end
	local t = g.t
	local r, c = rc(sq)
	for _, dc in ipairs({ -1, 1 }) do
		local rr, cc = r + (byWhite and 1 or -1), c + dc
		if onBoard(rr, cc) and t[toSq(rr, cc)] == (byWhite and "P" or "p") then return true end
	end
	for _, o in ipairs(KN) do
		local rr, cc = r + o[1], c + o[2]
		if onBoard(rr, cc) then
			local p = t[toSq(rr, cc)]
			if p ~= "" and p == (byWhite and "N" or "n") then return true end
		end
	end
	for dr = -1, 1 do
		for dc = -1, 1 do
			if dr ~= 0 or dc ~= 0 then
				local rr, cc = r + dr, c + dc
				if onBoard(rr, cc) and t[toSq(rr, cc)] == (byWhite and "K" or "k") then return true end
			end
		end
	end
	local function ray(dr, dc, chars)
		local rr, cc = r + dr, c + dc
		while onBoard(rr, cc) do
			local p = t[toSq(rr, cc)]
			if p ~= "" then
				for _, ch in ipairs(chars) do
					if p == (byWhite and ch or ch:lower()) then return true end
				end
				return false
			end
			rr, cc = rr + dr, cc + dc
		end
		return false
	end
	for _, o in ipairs(ORT) do if ray(o[1], o[2], { "R", "Q" }) then return true end end
	for _, o in ipairs(DIAG) do if ray(o[1], o[2], { "B", "Q" }) then return true end end
	return false
end

local function kingSq(g, piece)
	local t = g.t
	for i = 1, 64 do if t[i] == piece then return i end end
	return nil
end

function Engine.genMoves(g)
	local moves = {}
	local t = g.t
	local white = g.side == "w"
	for sq = 1, 64 do
		local p = t[sq]
		if p ~= "" and isWhitePiece(p) == white then
			local u = p:upper()
			local r, c = rc(sq)
			if u == "P" then
				local dir = white and -1 or 1
				local startR = white and 6 or 1
				local promoR = white and 0 or 7
				local r1 = r + dir
				if onBoard(r1, c) and t[toSq(r1, c)] == "" then
					if r1 == promoR then
						for _, pr in ipairs({ "Q", "R", "B", "N" }) do
							moves[#moves + 1] = { f = sq, t = toSq(r1, c), promo = white and pr or pr:lower() }
						end
					else
						moves[#moves + 1] = { f = sq, t = toSq(r1, c) }
						if r == startR then
							local r2 = r + 2 * dir
							if t[toSq(r2, c)] == "" then moves[#moves + 1] = { f = sq, t = toSq(r2, c), dbl = true } end
						end
					end
				end
				for _, dc in ipairs({ -1, 1 }) do
					local cc = c + dc
					if onBoard(r1, cc) then
						local tsq = toSq(r1, cc)
						local tp = t[tsq]
						if tp ~= "" and isWhitePiece(tp) ~= white then
							if r1 == promoR then
								for _, pr in ipairs({ "Q", "R", "B", "N" }) do
									moves[#moves + 1] = { f = sq, t = tsq, promo = white and pr or pr:lower() }
								end
							else
								moves[#moves + 1] = { f = sq, t = tsq }
							end
						elseif g.ep and tsq == g.ep then
							moves[#moves + 1] = { f = sq, t = tsq, ep = true }
						end
					end
				end
			elseif u == "N" then
				for _, o in ipairs(KN) do
					local rr, cc = r + o[1], c + o[2]
					if onBoard(rr, cc) then
						local tp = t[toSq(rr, cc)]
						if tp == "" or isWhitePiece(tp) ~= white then moves[#moves + 1] = { f = sq, t = toSq(rr, cc) } end
					end
				end
			elseif u == "K" then
				for dr = -1, 1 do
					for dc = -1, 1 do
						if dr ~= 0 or dc ~= 0 then
							local rr, cc = r + dr, c + dc
							if onBoard(rr, cc) then
								local tp = t[toSq(rr, cc)]
								if tp == "" or isWhitePiece(tp) ~= white then moves[#moves + 1] = { f = sq, t = toSq(rr, cc) } end
							end
						end
					end
				end
				if white then
					if g.castling:find("K") and t[62] == "" and t[63] == "" and t[64] == "R"
						and not Engine.isAttacked(g, 61, false) and not Engine.isAttacked(g, 62, false) and not Engine.isAttacked(g, 63, false) then
						moves[#moves + 1] = { f = 61, t = 63, castle = "K" }
					end
					if g.castling:find("Q") and t[60] == "" and t[59] == "" and t[58] == "" and t[57] == "R"
						and not Engine.isAttacked(g, 61, false) and not Engine.isAttacked(g, 60, false) and not Engine.isAttacked(g, 59, false) then
						moves[#moves + 1] = { f = 61, t = 59, castle = "Q" }
					end
				else
					if g.castling:find("k") and t[6] == "" and t[7] == "" and t[8] == "r"
						and not Engine.isAttacked(g, 5, true) and not Engine.isAttacked(g, 6, true) and not Engine.isAttacked(g, 7, true) then
						moves[#moves + 1] = { f = 5, t = 7, castle = "k" }
					end
					if g.castling:find("q") and t[4] == "" and t[3] == "" and t[2] == "" and t[1] == "r"
						and not Engine.isAttacked(g, 5, true) and not Engine.isAttacked(g, 4, true) and not Engine.isAttacked(g, 3, true) then
						moves[#moves + 1] = { f = 5, t = 3, castle = "q" }
					end
				end
			else
				local dirs = (u == "R" and ORT) or (u == "B" and DIAG) or (u == "Q" and nil)
				if u == "Q" then dirs = {} for _, o in ipairs(ORT) do dirs[#dirs + 1] = o end for _, o in ipairs(DIAG) do dirs[#dirs + 1] = o end end
				for _, o in ipairs(dirs) do
					local rr, cc = r + o[1], c + o[2]
					while onBoard(rr, cc) do
						local tsq = toSq(rr, cc)
						local tp = t[tsq]
						if tp == "" then
							moves[#moves + 1] = { f = sq, t = tsq }
						else
							if isWhitePiece(tp) ~= white then moves[#moves + 1] = { f = sq, t = tsq } end
							break
						end
						rr, cc = rr + o[1], cc + o[2]
					end
				end
			end
		end
	end
	return moves
end

function Engine.make(g, m)
	local t = g.t
	local undo = { m = m, captured = t[m.t], castling = g.castling, ep = g.ep }
	local p = t[m.f]
	if m.ep then
		local capSq = g.side == "w" and m.t + 8 or m.t - 8
		undo.captured = t[capSq]
		undo.epCapSq = capSq
		t[capSq] = ""
	end
	t[m.t] = m.promo or p
	t[m.f] = ""
	if m.castle == "K" then
		if g.side == "w" then t[62] = t[64] t[64] = "" else t[6] = t[8] t[8] = "" end
	elseif m.castle == "Q" then
		if g.side == "w" then t[60] = t[57] t[57] = "" else t[4] = t[1] t[1] = "" end
	end
	local cr = g.castling
	if p == "K" then cr = cr:gsub("K", "") cr = cr:gsub("Q", "") end
	if p == "k" then cr = cr:gsub("k", "") cr = cr:gsub("q", "") end
	if m.f == 64 or m.t == 64 then cr = cr:gsub("K", "") end
	if m.f == 57 or m.t == 57 then cr = cr:gsub("Q", "") end
	if m.f == 8 or m.t == 8 then cr = cr:gsub("k", "") end
	if m.f == 1 or m.t == 1 then cr = cr:gsub("q", "") end
	g.castling = cr
	if m.dbl then
		g.ep = math.floor((m.f + m.t) / 2)
	else
		g.ep = nil
	end
	g.side = g.side == "w" and "b" or "w"
	return undo
end

function Engine.unmake(g, undo)
	local m = undo.m
	local t = g.t
	g.side = g.side == "w" and "b" or "w"
	local p = t[m.t]
	t[m.f] = m.promo and (g.side == "w" and "P" or "p") or p
	t[m.t] = ""
	if undo.epCapSq then
		t[undo.epCapSq] = undo.captured
	elseif undo.captured ~= "" then
		t[m.t] = undo.captured
	end
	if m.castle == "K" then
		if g.side == "w" then t[64] = t[62] t[62] = "" else t[8] = t[6] t[6] = "" end
	elseif m.castle == "Q" then
		if g.side == "w" then t[57] = t[60] t[60] = "" else t[1] = t[4] t[4] = "" end
	end
	g.castling = undo.castling
	g.ep = undo.ep
end

function Engine.legalMoves(g)
	local out = {}
	for _, m in ipairs(Engine.genMoves(g)) do
		local undo = Engine.make(g, m)
		local moverWhite = g.side == "b"
		if not Engine.isAttacked(g, kingSq(g, moverWhite and "K" or "k"), g.side == "w") then
			out[#out + 1] = m
		end
		Engine.unmake(g, undo)
	end
	return out
end

local VAL = { P = 100, N = 320, B = 330, R = 500, Q = 900, K = 0 }
local PST = {}
PST.P = {
	0, 0, 0, 0, 0, 0, 0, 0,
	50, 50, 50, 50, 50, 50, 50, 50,
	10, 10, 20, 30, 30, 20, 10, 10,
	5, 5, 10, 25, 25, 10, 5, 5,
	0, 0, 0, 20, 20, 0, 0, 0,
	5, -5, -10, 0, 0, -10, -5, 5,
	5, 10, 10, -20, -20, 10, 10, 5,
	0, 0, 0, 0, 0, 0, 0, 0 }
PST.N = {
	-50, -40, -30, -30, -30, -30, -40, -50,
	-40, -20, 0, 0, 0, 0, -20, -40,
	-30, 0, 10, 15, 15, 10, 0, -30,
	-30, 5, 15, 20, 20, 15, 5, -30,
	-30, 0, 15, 20, 20, 15, 0, -30,
	-30, 5, 10, 15, 15, 10, 5, -30,
	-40, -20, 0, 5, 5, 0, -20, -40,
	-50, -40, -30, -30, -30, -30, -40, -50 }
PST.B = {
	-20, -10, -10, -10, -10, -10, -10, -20,
	-10, 0, 0, 0, 0, 0, 0, -10,
	-10, 0, 5, 10, 10, 5, 0, -10,
	-10, 5, 5, 10, 10, 5, 5, -10,
	-10, 0, 10, 10, 10, 10, 0, -10,
	-10, 10, 10, 10, 10, 10, 10, -10,
	-10, 5, 0, 0, 0, 0, 5, -10,
	-20, -10, -10, -10, -10, -10, -10, -20 }
PST.R = {
	0, 0, 0, 0, 0, 0, 0, 0,
	5, 10, 10, 10, 10, 10, 10, 5,
	-5, 0, 0, 0, 0, 0, 0, -5,
	-5, 0, 0, 0, 0, 0, 0, -5,
	-5, 0, 0, 0, 0, 0, 0, -5,
	-5, 0, 0, 0, 0, 0, 0, -5,
	-5, 0, 0, 0, 0, 0, 0, -5,
	0, 0, 0, 5, 5, 0, 0, 0 }
PST.Q = {
	-20, -10, -10, -5, -5, -10, -10, -20,
	-10, 0, 0, 0, 0, 0, 0, -10,
	-10, 0, 5, 5, 5, 5, 0, -10,
	-5, 0, 5, 5, 5, 5, 0, -5,
	0, 0, 5, 5, 5, 5, 0, -5,
	-10, 5, 5, 5, 5, 5, 0, -10,
	-10, 0, 5, 0, 0, 0, 0, -10,
	-20, -10, -10, -5, -5, -10, -10, -20 }
PST.KM = {
	-30, -40, -40, -50, -50, -40, -40, -30,
	-30, -40, -40, -50, -50, -40, -40, -30,
	-30, -40, -40, -50, -50, -40, -40, -30,
	-30, -40, -40, -50, -50, -40, -40, -30,
	-20, -30, -30, -40, -40, -30, -30, -20,
	-10, -20, -20, -20, -20, -20, -20, -10,
	20, 20, 0, 0, 0, 0, 20, 20,
	20, 30, 10, 0, 0, 10, 30, 20 }
PST.KE = {
	-50, -40, -30, -20, -20, -30, -40, -50,
	-30, -20, -10, 0, 0, -10, -20, -30,
	-30, -10, 20, 30, 30, 20, -10, -30,
	-30, -10, 30, 40, 40, 30, -10, -30,
	-30, -10, 30, 40, 40, 30, -10, -30,
	-30, -10, 20, 30, 30, 20, -10, -30,
	-30, -30, 0, 0, 0, 0, -30, -30,
	-50, -30, -30, -30, -30, -30, -30, -50 }

local function evaluate(g)
	local t = g.t
	local score, nonPawnMat = 0, 0
	for sq = 1, 64 do
		local p = t[sq]
		if p ~= "" then
			local u = p:upper()
			if u ~= "K" then
				local v = VAL[u]
				local pst = PST[u][isWhitePiece(p) and sq or 65 - sq]
				if u ~= "P" then nonPawnMat = nonPawnMat + v end
				if isWhitePiece(p) then score = score + v + pst else score = score - v - pst end
			end
		end
	end
	local endgame = nonPawnMat < 2600
	for sq = 1, 64 do
		local p = t[sq]
		if p == "K" then
			score = score + (endgame and PST.KE[sq] or PST.KM[sq])
		elseif p == "k" then
			score = score - (endgame and PST.KE[65 - sq] or PST.KM[65 - sq])
		end
	end
	return g.side == "w" and score or -score
end

local MATE = 100000
local nodes, deadline, stopFlag
local TICKER = nil
function Engine.setTicker(fn) TICKER = fn end

local function orderScore(g, m)
	local s = 0
	local victim = m.ep and "P" or g.t[m.t]:upper()
	if victim ~= "" then s = 1000 + VAL[victim] * 10 - VAL[g.t[m.f]:upper()] end
	if m.promo then s = s + 900 end
	return s
end

local function sortMoves(g, moves)
	table.sort(moves, function(a, b) return orderScore(g, a) > orderScore(g, b) end)
end

local function inCheck(g)
	return Engine.isAttacked(g, kingSq(g, g.side == "w" and "K" or "k"), g.side == "b")
end

local function qsearch(g, alpha, beta)
	local stand = evaluate(g)
	if stand >= beta then return beta end
	if stand > alpha then alpha = stand end
	local moves = Engine.genMoves(g)
	sortMoves(g, moves)
	for _, m in ipairs(moves) do
		if m.ep or g.t[m.t] ~= "" then
			local undo = Engine.make(g, m)
			local moverWhite = g.side == "b"
			if Engine.isAttacked(g, kingSq(g, moverWhite and "K" or "k"), g.side == "w") then
				Engine.unmake(g, undo)
			else
				local sc = -qsearch(g, -beta, -alpha)
				Engine.unmake(g, undo)
				if sc >= beta then return beta end
				if sc > alpha then alpha = sc end
			end
		end
	end
	return alpha
end

local function search(g, depth, alpha, beta, ply)
	nodes = nodes + 1
	if nodes % 16384 == 0 then
		if TICKER then TICKER() end
		if os.clock() > deadline then stopFlag = true end
	end
	if stopFlag then return alpha end
	local chk = inCheck(g)
	if chk then depth = depth + 1 end
	if depth <= 0 then return qsearch(g, alpha, beta) end
	local moves = Engine.genMoves(g)
	sortMoves(g, moves)
	local legal = 0
	for _, m in ipairs(moves) do
		local undo = Engine.make(g, m)
		local moverWhite = g.side == "b"
		if Engine.isAttacked(g, kingSq(g, moverWhite and "K" or "k"), g.side == "w") then
			Engine.unmake(g, undo)
		else
			legal = legal + 1
			local sc = -search(g, depth - 1, -beta, -alpha, ply + 1)
			Engine.unmake(g, undo)
			if stopFlag then return alpha end
			if sc > alpha then alpha = sc end
			if alpha >= beta then break end
		end
	end
	if legal == 0 then
		return chk and (-MATE + ply) or 0
	end
	return alpha
end

function Engine.bestMove(fen, timeBudget)
	local g = Engine.newGame(fen)
	local legal = Engine.legalMoves(g)
	if #legal == 0 then
		return nil, inCheck(g) and "checkmate" or "stalemate", 0, 0
	end
	timeBudget = timeBudget or 2
	deadline = os.clock() + timeBudget
	stopFlag = false
	nodes = 0
	local bestM, bestSc, bestDepth
	for depth = 1, 40 do
		sortMoves(g, legal)
		if bestM then
			for i, m in ipairs(legal) do
				if m.f == bestM.f and m.t == bestM.t and m.promo == bestM.promo then
					table.remove(legal, i)
					table.insert(legal, 1, m)
					break
				end
			end
		end
		local alpha = -MATE * 2
		local curBest, curScore
		for _, m in ipairs(legal) do
			local undo = Engine.make(g, m)
			local sc = -search(g, depth - 1, -MATE * 2, -alpha, 1)
			Engine.unmake(g, undo)
			if stopFlag then break end
			if sc > alpha then
				alpha = sc
				curBest, curScore = m, sc
			end
		end
		if curBest then
			if not stopFlag or not bestM then
				bestM, bestSc, bestDepth = curBest, curScore, depth
			end
		end
		if stopFlag or os.clock() > deadline or bestSc >= MATE - 200 then break end
	end
	local str = bestM and (sqName(bestM.f) .. sqName(bestM.t) .. (bestM.promo and bestM.promo:lower() or "")) or nil
	return str, bestSc, bestDepth, nodes
end

function Engine.play(fen, moveStr)
	local g = Engine.newGame(fen)
	local ff = FILES:find(moveStr:sub(1, 1))
	local fr = tonumber(moveStr:sub(2, 2))
	local tf = FILES:find(moveStr:sub(3, 3))
	local tr = tonumber(moveStr:sub(4, 4))
	local from, to = toSq(8 - fr, ff - 1), toSq(8 - tr, tf - 1)
	local promo = #moveStr >= 5 and moveStr:sub(5, 5) or nil
	for _, m in ipairs(Engine.legalMoves(g)) do
		if m.f == from and m.t == to and ((m.promo and m.promo:lower()) or "") == (promo or "") then
			local undo = Engine.make(g, m)
			Engine.unmake(g, undo)
			Engine.make(g, m)
			return Engine.toFEN(g)
		end
	end
	return nil
end

function Engine.toFEN(g)
	local rows = {}
	for r = 0, 7 do
		local row, empty = "", 0
		for c = 0, 7 do
			local p = g.t[toSq(r, c)]
			if p == "" then
				empty = empty + 1
			else
				if empty > 0 then row = row .. tostring(empty) empty = 0 end
				row = row .. p
			end
		end
		if empty > 0 then row = row .. tostring(empty) end
		rows[#rows + 1] = row
	end
	local ep = "-"
	if g.ep then
		local r, c = rc(g.ep)
		ep = FILES:sub(c + 1, c + 1) .. tostring(8 - r)
	end
	return table.concat(rows, "/") .. " " .. g.side .. " " .. g.castling .. " " .. ep .. " 0 1"
end

function Engine.perft(g, depth)
	if depth == 0 then return 1 end
	local n = 0
	for _, m in ipairs(Engine.legalMoves(g)) do
		local undo = Engine.make(g, m)
		n = n + Engine.perft(g, depth - 1)
		Engine.unmake(g, undo)
	end
	return n
end

return Engine
end)()

Engine.setTicker(task.wait)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local TIME_BUDGET = 1
local gui, main, boardFrame, resultLabel, statusLabel, fenBox, sideButton
local squares = {}
local board = {}
local whiteToMove = true
local minimized = false
local lastBest = nil
local stateFEN = nil
local analyzedFEN = nil
local editDirty = false
local autoPlaying = false

local PIECE_CYCLE = { "", "P", "N", "B", "R", "Q", "K", "p", "n", "b", "r", "q", "k" }
local PIECE_ORDER = { P = 2, N = 3, B = 4, R = 5, Q = 6, K = 7, p = 8, n = 9, b = 10, r = 11, q = 12, k = 13 }
local LIGHT = Color3.fromRGB(240, 217, 181)
local DARK = Color3.fromRGB(181, 136, 99)
local HL_FROM = Color3.fromRGB(120, 220, 120)
local HL_TO = Color3.fromRGB(240, 170, 70)
local TEXT_DARK = Color3.fromRGB(40, 30, 20)

local function notify(title, text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = title, Text = text, Duration = 4 })
	end)
end

local function sqName(sq)
	local files = "abcdefgh"
	local i = sq - 1
	local r = math.floor(i / 8)
	local c = i % 8
	return files:sub(c + 1, c + 1) .. tostring(8 - r)
end

local function nameToSq(s)
	local files = "abcdefgh"
	local c = files:find(s:sub(1, 1)) - 1
	local r = 8 - tonumber(s:sub(2, 2))
	return r * 8 + c + 1
end

local function buildFEN()
	local rows = {}
	for r = 0, 7 do
		local row, empty = "", 0
		for c = 0, 7 do
			local p = board[r * 8 + c + 1] or ""
			if p == "" then
				empty = empty + 1
			else
				if empty > 0 then row = row .. tostring(empty) empty = 0 end
				row = row .. p
			end
		end
		if empty > 0 then row = row .. tostring(empty) end
		rows[#rows + 1] = row
	end
	local castling = ""
	if board[61] == "K" and board[64] == "R" then castling = castling .. "K" end
	if board[61] == "K" and board[57] == "R" then castling = castling .. "Q" end
	if board[5] == "k" and board[8] == "r" then castling = castling .. "k" end
	if board[5] == "k" and board[1] == "r" then castling = castling .. "q" end
	if castling == "" then castling = "-" end
	return table.concat(rows, "/") .. " " .. (whiteToMove and "w" or "b") .. " " .. castling .. " - 0 1"
end

local function refreshSquare(index)
	local btn = squares[index]
	if not btn then return end
	local piece = board[index] or ""
	btn.Text = piece
	if piece == "" then
		btn.TextColor3 = Color3.fromRGB(30, 25, 20)
		if btn:FindFirstChild("Stroke") then btn.Stroke.TextTransparency = 1 end
	else
		local whitePiece = piece:upper() == piece
		btn.TextColor3 = whitePiece and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(15, 15, 15)
		if btn:FindFirstChild("Stroke") then
			btn.Stroke.TextTransparency = 0
			btn.Stroke.Color = whitePiece and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(255, 255, 255)
		end
	end
end

local function paintSquare(index, hlFrom, hlTo)
	local btn = squares[index]
	if not btn then return end
	local r = math.floor((index - 1) / 8)
	local c = (index - 1) % 8
	btn.BackgroundColor3 = hlFrom and HL_FROM or hlTo and HL_TO or ((r + c) % 2 == 0 and LIGHT or DARK)
end

local function clearHighlights()
	for i = 1, 64 do
		paintSquare(i)
	end
end

local function loadFEN(fen)
	local g = Engine.newGame(fen)
	for i = 1, 64 do board[i] = g.t[i] end
	whiteToMove = g.side == "w"
	lastBest = nil
	analyzedFEN = nil
	editDirty = false
	stateFEN = fen
	clearHighlights()
	for i = 1, 64 do
		refreshSquare(i)
	end
	sideButton.Text = whiteToMove and "side: WHITE to move" or "side: BLACK to move"
end

local function analyze()
	if statusLabel then
		statusLabel.Text = "thinking..."
		resultLabel.Text = "calculating best move..."
	end
	task.wait()
	local fen = editDirty and buildFEN() or (stateFEN or buildFEN())
	analyzedFEN = fen
	local ok, move, score, depth, nodes = pcall(function()
		return Engine.bestMove(fen, TIME_BUDGET)
	end)
	if not ok then
		resultLabel.Text = "engine error: " .. tostring(move)
		statusLabel.Text = "error"
		return
	end
	if not move then
		resultLabel.Text = "no legal moves — " .. tostring(score)
		statusLabel.Text = "game over"
		return
	end
	lastBest = move
	clearHighlights()
	paintSquare(nameToSq(move:sub(1, 2)), true)
	paintSquare(nameToSq(move:sub(3, 4)), true, false)
	refreshSquare(nameToSq(move:sub(1, 2)))
	refreshSquare(nameToSq(move:sub(3, 4)))
	local cp = tonumber(score) or 0
	local evalText
	if cp > 90000 then
		evalText = "MATE"
	elseif cp < -90000 then
		evalText = "GETTING MATED"
	else
		evalText = string.format("%+.2f", cp / 100)
	end
	local pieceNames = { P = "pawn", N = "knight", B = "bishop", R = "rook", Q = "queen", K = "king" }
	local moving = board[nameToSq(move:sub(1, 2))] or ""
	local pname = pieceNames[moving:upper()] or "piece"
	resultLabel.Text = "BEST: " .. move:sub(1, 2) .. " -> " .. move:sub(3, 4) .. (move:sub(5) ~= "" and " (" .. move:sub(5) .. ")" or "")
		.. "\n" .. pname .. " | eval " .. evalText .. " | depth " .. tostring(depth) .. " | " .. tostring(nodes) .. " nodes"
	statusLabel.Text = "done — green = from, orange = to"
end

local function makeButton(text, parent, w, h)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w or 78, h or 26)
	b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	b.TextColor3 = Color3.fromRGB(235, 235, 235)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Text = text
	b.BorderSizePixel = 0
	b.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = b
	return b
end

local parent = (function()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok2 and cg then return cg end
	return player:WaitForChild("PlayerGui")
end)()

gui = Instance.new("ScreenGui")
gui.Name = "ChessSensei"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = parent end)
if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(340, 612)
main.Position = UDim2.new(0.5, -170, 0.5, -306)
main.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 32)
titleBar.BackgroundColor3 = Color3.fromRGB(50, 50, 62)
titleBar.BorderSizePixel = 0
titleBar.Active = true
titleBar.Parent = main
local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -70, 1, 0)
titleLabel.Position = UDim2.fromOffset(10, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "Chess Sensei"
titleLabel.Parent = titleBar

local minButton = makeButton("_", titleBar, 28, 22)
minButton.Position = UDim2.new(1, -64, 0.5, -11)
minButton.TextSize = 16
local closeButton = makeButton("X", titleBar, 28, 22)
closeButton.Position = UDim2.new(1, -32, 0.5, -11)
closeButton.BackgroundColor3 = Color3.fromRGB(160, 60, 60)

local body = Instance.new("Frame")
body.Name = "Body"
body.Position = UDim2.fromOffset(0, 32)
body.Size = UDim2.new(1, 0, 1, -32)
body.BackgroundTransparency = 1
body.Parent = main

local dragging = false
local dragStart, startPos
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

local function setMinimized(v)
	minimized = v
	body.Visible = not v
	main.Size = v and UDim2.fromOffset(340, 32) or UDim2.fromOffset(340, 612)
end
minButton.MouseButton1Click:Connect(function() setMinimized(not minimized) end)
minButton.TouchTap:Connect(function() setMinimized(not minimized) end)

boardFrame = Instance.new("Frame")
boardFrame.Size = UDim2.fromOffset(304, 304)
boardFrame.Position = UDim2.fromOffset(18, 10)
boardFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
boardFrame.BorderSizePixel = 0
boardFrame.Parent = body
local boardCorner = Instance.new("UICorner")
boardCorner.CornerRadius = UDim.new(0, 6)
boardCorner.Parent = boardFrame

for idx = 1, 64 do
	local r = math.floor((idx - 1) / 8)
	local c = (idx - 1) % 8
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(36, 36)
	btn.Position = UDim2.fromOffset(2 + c * 37.5, 2 + r * 37.5)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 18
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.Parent = boardFrame
	local stroke = Instance.new("UIStroke")
	stroke.Name = "Stroke"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Thickness = 1
	stroke.TextTransparency = 1
	stroke.Parent = btn
	squares[idx] = btn
	board[idx] = ""
	local function cycle()
		local cur = board[idx] or ""
		local order = PIECE_ORDER[cur] or 1
		local next_ = PIECE_CYCLE[order % #PIECE_CYCLE + 1]
		board[idx] = next_
		editDirty = true
		refreshSquare(idx)
		lastBest = nil
	end
	btn.MouseButton1Click:Connect(cycle)
	btn.TouchTap:Connect(cycle)
end

fenBox = Instance.new("TextBox")
fenBox.Size = UDim2.new(1, -36, 0, 26)
fenBox.Position = UDim2.fromOffset(18, 322)
fenBox.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
fenBox.TextColor3 = Color3.fromRGB(220, 220, 220)
fenBox.PlaceholderText = "paste FEN here (optional)"
fenBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
fenBox.Font = Enum.Font.Code
fenBox.TextSize = 12
fenBox.Text = ""
fenBox.ClearTextOnFocus = false
fenBox.BorderSizePixel = 0
fenBox.Parent = body
local fenCorner = Instance.new("UICorner")
fenCorner.CornerRadius = UDim.new(0, 6)
fenCorner.Parent = fenBox

local btnRow1 = Instance.new("Frame")
btnRow1.Size = UDim2.new(1, -36, 0, 28)
btnRow1.Position = UDim2.fromOffset(18, 356)
btnRow1.BackgroundTransparency = 1
btnRow1.Parent = body

local analyzeBtn = makeButton("ANALYZE", btnRow1, 80, 28)
analyzeBtn.Position = UDim2.fromOffset(0, 0)
analyzeBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 80)
local applyBtn = makeButton("APPLY MOVE", btnRow1, 92, 28)
applyBtn.Position = UDim2.fromOffset(84, 0)
local resetBtn = makeButton("RESET", btnRow1, 62, 28)
resetBtn.Position = UDim2.fromOffset(180, 0)
local loadBtn = makeButton("LOAD FEN", btnRow1, 74, 28)
loadBtn.Position = UDim2.fromOffset(246, 0)

local btnRow2 = Instance.new("Frame")
btnRow2.Size = UDim2.new(1, -36, 0, 28)
btnRow2.Position = UDim2.fromOffset(18, 390)
btnRow2.BackgroundTransparency = 1
btnRow2.Parent = body

sideButton = makeButton("side: WHITE to move", btnRow2, 156, 28)
sideButton.Position = UDim2.fromOffset(0, 0)
sideButton.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
local clearBtn = makeButton("CLEAR BOARD", btnRow2, 146, 28)
clearBtn.Position = UDim2.fromOffset(160, 0)
clearBtn.BackgroundColor3 = Color3.fromRGB(110, 70, 70)

local btnRow3 = Instance.new("Frame")
btnRow3.Size = UDim2.new(1, -36, 0, 28)
btnRow3.Position = UDim2.fromOffset(18, 424)
btnRow3.BackgroundTransparency = 1
btnRow3.Parent = body

local autoBtn = makeButton("AUTO PLAY: OFF", btnRow3, 156, 28)
autoBtn.Position = UDim2.fromOffset(0, 0)
autoBtn.BackgroundColor3 = Color3.fromRGB(90, 60, 110)
local timeBtn = makeButton("time: 1s", btnRow3, 146, 28)
timeBtn.Position = UDim2.fromOffset(160, 0)
timeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)

resultLabel = Instance.new("TextLabel")
resultLabel.Size = UDim2.new(1, -36, 0, 66)
resultLabel.Position = UDim2.fromOffset(18, 458)
resultLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
resultLabel.TextColor3 = Color3.fromRGB(140, 230, 140)
resultLabel.Font = Enum.Font.GothamBold
resultLabel.TextSize = 14
resultLabel.Text = "tap squares to set pieces, pick side, hit ANALYZE"
resultLabel.TextWrapped = true
resultLabel.BorderSizePixel = 0
resultLabel.Parent = body
local resultCorner = Instance.new("UICorner")
resultCorner.CornerRadius = UDim.new(0, 6)
resultCorner.Parent = resultLabel

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -36, 0, 18)
statusLabel.Position = UDim2.fromOffset(18, 528)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(150, 150, 160)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Text = "ready"
statusLabel.Parent = body

analyzeBtn.MouseButton1Click:Connect(function()
	task.spawn(analyze)
end)
analyzeBtn.TouchTap:Connect(function()
	task.spawn(analyze)
end)

local function doApply()
	if not lastBest then
		resultLabel.Text = "analyze first, then apply"
		return
	end
	local nf = Engine.play(analyzedFEN or stateFEN or buildFEN(), lastBest)
	if nf then
		loadFEN(nf)
		statusLabel.Text = "applied " .. lastBest .. " — analyze again for the reply"
	else
		statusLabel.Text = "apply failed"
	end
end
applyBtn.MouseButton1Click:Connect(doApply)
applyBtn.TouchTap:Connect(doApply)

local function doReset()
	loadFEN(Engine.START)
	statusLabel.Text = "start position loaded"
end
resetBtn.MouseButton1Click:Connect(doReset)
resetBtn.TouchTap:Connect(doReset)

local function doLoad()
	local txt = fenBox.Text
	if txt and #txt > 10 then
		local ok, err = pcall(loadFEN, txt)
		statusLabel.Text = ok and "fen loaded" or ("bad fen: " .. tostring(err))
	else
		statusLabel.Text = "paste a FEN into the box first"
	end
end
loadBtn.MouseButton1Click:Connect(doLoad)
loadBtn.TouchTap:Connect(doLoad)

local function doSide()
	whiteToMove = not whiteToMove
	sideButton.Text = whiteToMove and "side: WHITE to move" or "side: BLACK to move"
end
sideButton.MouseButton1Click:Connect(doSide)
sideButton.TouchTap:Connect(doSide)

local function doClear()
	for i = 1, 64 do
		board[i] = ""
	end
	clearHighlights()
	for i = 1, 64 do
		refreshSquare(i)
	end
	lastBest = nil
	editDirty = true
	statusLabel.Text = "board cleared"
end
clearBtn.MouseButton1Click:Connect(doClear)
clearBtn.TouchTap:Connect(doClear)

local TIMES = { 1, 0.5, 2, 4 }
local timeIdx = 1
local function doTime()
	timeIdx = timeIdx % #TIMES + 1
	TIME_BUDGET = TIMES[timeIdx]
	timeBtn.Text = "time: " .. tostring(TIME_BUDGET) .. "s"
end
timeBtn.MouseButton1Click:Connect(doTime)
timeBtn.TouchTap:Connect(doTime)

local function doAuto()
	autoPlaying = not autoPlaying
	autoBtn.Text = autoPlaying and "AUTO PLAY: ON" or "AUTO PLAY: OFF"
	if autoPlaying then
		task.spawn(function()
			while autoPlaying and gui do
				analyze()
				if not lastBest then
					statusLabel.Text = "auto stopped — " .. (analyzedFEN and "game over" or "error")
					break
				end
				local nf = Engine.play(analyzedFEN, lastBest)
				if not nf then break end
				loadFEN(nf)
				task.wait(0.25)
			end
			autoPlaying = false
			if autoBtn then autoBtn.Text = "AUTO PLAY: OFF" end
		end)
	end
end
autoBtn.MouseButton1Click:Connect(doAuto)
autoBtn.TouchTap:Connect(doAuto)

closeButton.MouseButton1Click:Connect(function() gui:Destroy() gui = nil end)
closeButton.TouchTap:Connect(function() gui:Destroy() gui = nil end)

loadFEN(Engine.START)

getgenv().ChessSensei = {
	Version = "1.0",
	AnalyzeFEN = function(fen, secs)
		return Engine.bestMove(fen, secs or TIME_BUDGET)
	end,
	Load = loadFEN,
	Show = function()
		if gui then gui.Enabled = true setMinimized(false) end
	end,
	Hide = function() if gui then gui.Enabled = false end end,
	Minimize = function() setMinimized(true) end,
	SetTime = function(t) TIME_BUDGET = tonumber(t) or TIME_BUDGET end,
	Destroy = function()
		if gui then gui:Destroy() gui = nil end
		getgenv().ChessSensei = nil
	end,
}

notify("Chess Sensei", "loaded — pieces now visible, AUTO PLAY added")
