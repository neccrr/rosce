--!strict
-- The interface every station handler follows. Handlers use no Roblox services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared.Types)

export type Random = (min: number, max: number) -> number
export type Effect = { reading: Types.Reading?, message: Types.Text? }
export type Verdict = { correct: boolean, expected: string?, given: string? }

export type Handler = {
	-- Private state for one player's run.
	newState: (case: Types.Case, random: Random) -> any,
	-- Called for each accepted action except answers. `status` is the scoring result.
	perform: (state: any, action: Types.Action, status: string) -> Effect,
	-- Decides whether a typed answer is right. `answers` holds all answers by field.
	judge: (
		state: any,
		field: string,
		value: string | number,
		answers: { [string]: string | number }
	) -> Verdict,
	-- A line to show all the time, such as what the scale reads.
	display: ((state: any) -> Types.Text?)?,
}

return {}
