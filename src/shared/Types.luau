--!strict

export type Text = { ID: string, EN: string }
export type Mode = "Practice" | "Exam"

-- One flat type for every action: which fields are used depends on `type`.
export type Action = {
	type: string, -- UseTool | Examine | Say | Equip | Remove | MoveJoint | Answer
	tool: string?,
	target: string?,
	technique: string?, -- Examine
	choice: string?, -- Say
	item: string?, -- Equip, Remove
	joint: string?, -- MoveJoint
	movement: string?, -- MoveJoint
	style: string?, -- MoveJoint: Active | Passive
	field: string?, -- Answer
	value: (string | number)?, -- Answer
}

export type Step = {
	id: string,
	text: Text,
	action: Action,
	points: number,
	critical: boolean?,
	after: { string }?,
	times: number?,
	hint: Text?,
	feedback: Text?,
}

export type Tool = {
	id: string,
	name: Text,
	action: string, -- UseTool | Examine
	technique: string?,
	targets: { string },
	-- Used straight away when picked, on its only target.
	instant: boolean?,
}

export type DialogueLine = { id: string, text: Text, reply: Text? }

export type Checklist = {
	station: string,
	title: Text,
	timeLimit: number?,
	tools: { Tool },
	dialogue: { DialogueLine },
	steps: { Step },
}

export type Patient = { name: string, age: number, sex: string }

export type Case = {
	id: string,
	patient: Patient,
	intro: Text,
	data: { [string]: any },
}

export type AnswerOption = { id: string, text: Text }
export type AnswerField = {
	kind: "number" | "choice",
	unit: string?,
	options: { AnswerOption }?,
}
export type AnswerInput = {
	field: string,
	label: Text,
	kind: string,
	unit: string?,
	options: { AnswerOption }?,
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
	feedback: Text?,
	given: string?,
	expected: string?,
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

export type StationStart = {
	station: string,
	title: Text,
	mode: Mode,
	position: number,
	total: number,
	patient: Patient,
	intro: Text,
	tools: { Tool },
	dialogue: { { id: string, text: Text } },
	answers: { AnswerInput },
	steps: { Step }?, -- Practice only
	timeLimit: number?,
	endsAt: number?, -- workspace:GetServerTimeNow() clock
	display: Text?,
}

export type ActionResult = {
	status: "correct" | "outOfOrder" | "repeat" | "wrong" | "noted" | "rejected",
	ticks: number,
	message: Text?,
	reading: Reading?,
	display: Text?,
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
