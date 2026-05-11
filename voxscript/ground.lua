#version 2
file = GetString("file", "testground.png", "script png")
heightScale = GetInt("scale", 64)
tileSize = GetInt("tilesize", 128)
hollow = GetInt("hollow", 0)

function init()
	matRock = CreateMaterial("rock", 0.3, 0.3, 0.3)
	matDirt = CreateMaterial("dirt", 0.26, 0.23, 0.20, 1, 0, 0.1)
	matGrass1 = CreateMaterial("unphysical", 0.17, 0.21, 0.15, 1, 0, 0.2)
	matGrass2 = CreateMaterial("unphysical", 0.19, 0.24, 0.17, 1, 0, 0.2)
	matTarmac = CreateMaterial("masonry", 0.35, 0.35, 0.35, 1, 0, 0.4)
	matTarmacTrack = CreateMaterial("masonry", 0.2, 0.2, 0.2, 1, 0, 0.3)
	matTarmacLine = CreateMaterial("dirt", 0.66, 0.57, 0.42, 1, 0, 0.1)
	
	LoadImage(file)
	
	w,h = GetImageSize()

	local maxSize = tileSize
	
	local y0 = 0
	while y0 < h-1 do
		local y1 = y0 + maxSize
		if y1 > h-1 then y1 = h-1 end

		local x0 = 0
		while x0 < w-1 do
			local x1 = x0 + maxSize
			if x1 > w-1 then x1 = w-1 end
			Vox(x0, 0, y0)
			Heightmap(x0, y0, x1, y1, heightScale, hollow==0)
			x0 = x1
		end
		y0 = y1
	end
end



-- ============================================================
-- MP callback wrappers (added for Teardown v2 multiplayer)
-- Routes legacy SP top-level callbacks (init/tick/update/draw)
-- through the client.* table so the mod runs in MP context.
-- Phase 2/3 will migrate server-only mutations to server.* via
-- ServerCall. See MIGRATION_NOTES.md.
-- ============================================================
if client then
    if init   then function client.init()     init()     end end
    if tick   then function client.tick(dt)   tick(dt)   end end
    if update then function client.update(dt) update(dt) end end
    if draw   then function client.draw()     draw()     end end
end


-- ============================================================
-- Phase 2: server.* wrappers
-- AVF was written as a single-context SP mod. Routing the same
-- legacy callbacks to server.* in addition to client.* lets the
-- host's server-side Lua state execute world-mutating calls
-- (Shoot, MakeHole, Explosion, SetProperty, SetBodyTransform,
-- Spawn, Delete, Paint) that are SERVER ONLY in v2.
--
-- LIMITATIONS — read MIGRATION_NOTES.md:
--  * Resource loaders (LoadSound, LoadSprite) called from init()
--    run in BOTH contexts. Server context has no renderer; calls
--    return invalid handles. Audio/visual will only work for the
--    client copy. Acceptable for testing on solo-host.
--  * tick/update run twice on the host (once per context). This
--    is wasteful and may cause state divergence in long sessions.
--  * Pure rendering calls (DrawSprite, UI.*) inside tick will be
--    no-ops in server context but should not crash.
--  * draw() is NOT mapped to server.* — server has no draw hook.
-- ============================================================
if server then
    if init   then function server.init()     init()     end end
    if tick   then function server.tick(dt)   tick(dt)   end end
    if update then function server.update(dt) update(dt) end end
end
