--!strict
-- Allows a set number of requests per second. The caller passes in the time.

export type Limiter = { windowStart: number, count: number, max: number }

local RateLimiter = {}

function RateLimiter.new(maxPerSecond: number): Limiter
	return { windowStart = -math.huge, count = 0, max = maxPerSecond }
end

function RateLimiter.allow(limiter: Limiter, now: number): boolean
	if now - limiter.windowStart >= 1 then
		limiter.windowStart = now
		limiter.count = 0
	end
	limiter.count += 1
	return limiter.count <= limiter.max
end

return RateLimiter
