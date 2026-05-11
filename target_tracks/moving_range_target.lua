#version 2


track_distance = 2

function init() 
	track_driver = FindJoint("track_driver")
	turn_dial = FindJoint("turn_dial")

	track_driver_min, track_driver_max = GetJointLimits(track_driver)

	turn_dial_min, turn_dial_max = GetJointLimits(turn_dial)
	track_speed = math.random(4,8)

	change_dist = 0.92
	max_dist = 0.96
	side = "max"


	shift_time = 1
end


function tick()
	-- DebugWatch("track movement",GetJointMovement(track_driver))
	-- DebugWatch("track dist ",track_distance)
	-- DebugWatch("side  ",side)
	if(GetJointMovement(track_driver)<(track_driver_min+track_driver_max*(1-change_dist)) and side =="max") then 
		SetJointMotorTarget(turn_dial,turn_dial_min+turn_dial_max*(1-change_dist),track_speed)
		SetValue("track_distance",2,"linear",shift_time)
		side = "min"
	elseif(GetJointMovement(track_driver)>(track_driver_max*change_dist) and side =="min") then 
		SetJointMotorTarget(turn_dial,turn_dial_max*change_dist,track_speed)
		SetValue("track_distance",0,"linear",shift_time)
		side = "max"
	end

	if(track_distance == 0) then 
		SetJointMotorTarget(track_driver,track_driver_min+track_driver_max*(1-max_dist),track_speed)
		track_distance=1
	elseif(track_distance ==2) then 

		SetJointMotorTarget(track_driver,track_driver_max*max_dist,track_speed)
		track_distance=1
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
