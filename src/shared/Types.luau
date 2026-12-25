--!strict

export type Text = { ID: string, EN: string }
export type Mode = "Practice" | "Exam"

-- In a step, one field may be a list: every entry must then be done.
export type Action = {
	type: string, -- UseTool | Say | Equip | Remove | MoveJoint | Answer
	tool: any, -- UseTool
	target: any, -- UseTool
	choice: any, -- Say
	item: any, -- Equip, Remove
	joint: any, -- MoveJoint
	movement: any, -- MoveJoint
	style: any, -- MoveJoint: Active | Passive
	field: any, -- Answer
	value: any, -- Answer: string or number
}

export type Step = {
	id: string,
	section: string,
	text: Text,
	action: Action,
	points: number,
	critical: boolean,
	after: { string },
	times: number?,
	inOrder: boolean?,
	hint: Text?,
	feedback: Text?,
}

export type Tool = {
	id: string,
	name: Text,
	hands: boolean, -- always available, not picked up from the trolley
	instant: string?, -- used at once on this target
	moves: boolean, -- moves joints
}

export type DialogueLine = {
	id: string,
	topic: string,
	to: string?,
	text: Text,
	reply: Text?,
	posture: string?,
	clothes: string?,
}

export type Movement = { id: string, name: Text, result: Text }
export type Option = { id: string, text: Text }
export type Field = {
	kind: string?, -- "number", or a choice when `options` is given
	unit: string?,
	options: { Option }?,
	default: (string | number)?,
	tolerance: number?,
}

-- A checklist after ContentIndex.resolve: shared parts filled in for one case.
export type Checklist = {
	station: string,
	title: Text,
	timeLimit: number?,
	posture: string,
	clothing: string?,
	noPatient: boolean,
	sections: { { id: string, title: Text } },
	steps: { Step },
	tools: { Tool },
	places: { string }, -- body places the tools can be used on
	props: { string }, -- equipment that can be used
	dialogue: { DialogueLine },
	items: { [string]: Text },
	rom: { [string]: { Movement } },
	findings: { [string]: Text },
	fields: { [string]: Field },
}

export type Patient = {
	name: string,
	age: number,
	sex: string,
	job: Text,
	address: string,
	marital: Text,
	kind: string?, -- "baby" | "child"
}

export type Case = { id: string, patient: Patient, intro: Text, data: { [string]: any } }

export type AnswerInput = {
	field: string,
	section: string,
	label: Text,
	unit: string?,
	options: { Option }?,
}

export type Reading = { label: Text, value: number, unit: string }

export type RowStatus = "done" | "outOfOrder" | "partial" | "incorrect" | "missed"

export type ScoreRow = {
	text: Text,
	status: RowStatus,
	earned: number,
	points: number,
	critical: boolean,
	flagged: boolean,
	count: number,
	times: number,
	action: Action,
	feedback: Text?,
	given: Text?,
	expected: Text?,
}

export type ScoreCard = {
	station: string,
	title: Text,
	mode: Mode,
	caseId: string,
	percent: number,
	earned: number,
	possible: number,
	done: number,
	missed: number,
	flagged: number,
	wrongActions: number,
	timeUsed: number,
	timeLimit: number?,
	timedOut: boolean,
	rows: { ScoreRow },
	newBest: boolean?,
}

-- What the client draws in the room: it belongs to one player's session.
export type RoomState = {
	posture: string,
	covered: boolean,
	worn: { string },
}

export type StationStart = {
	station: string,
	title: Text,
	mode: Mode,
	position: number,
	total: number,
	patient: { sex: string, kind: string? },
	intro: Text,
	tools: { Tool },
	places: { string },
	props: { string },
	dialogue: { { id: string, topic: string, to: string?, text: Text } },
	answers: { AnswerInput },
	cards: { Text },
	items: { [string]: Text },
	rom: { [string]: { { id: string, name: Text } } },
	sections: { { id: string, title: Text } },
	steps: { Step }?, -- Practice only
	noPatient: boolean,
	clothing: string?,
	room: RoomState,
	timeLimit: number?,
	endsAt: number?, -- workspace:GetServerTimeNow() clock
	display: Text?,
}

export type ActionResult = {
	status: "correct" | "outOfOrder" | "repeat" | "wrong" | "noted" | "blocked" | "rejected",
	ticks: number,
	message: Text?,
	reading: Reading?,
	display: Text?,
	room: RoomState?,
	limited: boolean?, -- a joint that did not move fully
	progress: { [string]: number }?, -- Practice only: step id -> times done
	action: Action?,
}

export type BestScore = { percent: number, timeUsed: number, savedAt: number }

export type LobbyState = {
	stations: { { id: string, title: Text, available: boolean } },
	best: { [string]: BestScore },
	savingAvailable: boolean,
}

export type ExamReport = { cards: { ScoreCard }, percent: number, flagged: number }

return {}
