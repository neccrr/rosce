# OSCE Sim

A Roblox game for first-year medical students to practise the OSCE, a clinical skills exam. Players work through stations with a patient, an examiner and a checklist, in Indonesian or English.

| Station | Status |
|---|---|
| 1. Medical Interview | planned |
| 2. PPE | planned |
| 3. Physical Exam | planned |
| 4. Anthropometry | ready |
| 5. Limb Exam | planned |
| 6. Integrated | planned |

**Practice** shows the checklist with hints and has no timer. **Exam** runs every ready station in order, with a timer and no hints, then shows a full report. Only Exam scores are saved.

> The checklists, cases and tables are placeholders. Replace them with your faculty's versions before you study from them.

## Play it without installing anything but Studio

1. Open the repository's **Actions** tab on GitHub and pick the latest successful run.
2. Download **OSCESim** under Artifacts and unzip it. Files are kept for 14 days.
3. Open `OSCESim.rbxl` in Roblox Studio and press **Play**.

To save scores, publish the place, then turn on **Enable Studio Access to API Services** in the experience's security settings. Without it the game still works, but scores last only until you leave.

## Set up Rojo

Use this if you want edits to appear in Studio as you make them.

1. Install [Rokit](https://github.com/rojo-rbx/rokit), which manages the tool versions.
2. In this folder, run `rokit install`. It installs the versions listed in `rokit.toml`.
3. Run `rojo plugin install` once to add the Rojo plugin to Studio.
4. Run `rojo serve`.
5. In Studio, open an empty Baseplate, delete the Baseplate and SpawnLocation parts, open the Rojo plugin and press **Connect**.

To build a place file instead, run `rojo build -o OSCESim.rbxl`.

## Edit the checklists

Everything you need to edit is in `src/shared/Content`. You can edit it on GitHub with the pencil button.

| Folder | Holds |
|---|---|
| `Checklists` | tools, things the player can say, and the scored steps |
| `Cases` | patients, and their true values |
| `Reference` | the BMI table, waist-to-hip cut-offs, and what palpation feels like |

All text has two versions: `ID` for Indonesian and `EN` for English.

### A step

```lua
{
	id = "waist",
	text = { ID = "Mengukur lingkar perut (3 kali)", EN = "Measure the waist (3 times)" },
	action = { type = "UseTool", tool = "TapeMeasure", target = "WaistMidpoint" },
	points = 3,
	times = 3,
	after = { "consent", "hand_hygiene" },
	critical = false,
	hint = { ID = "...", EN = "..." },
	feedback = { ID = "...", EN = "..." },
},
```

| Field | Meaning |
|---|---|
| `id` | A unique name. Players never see it. |
| `text` | What the checklist and score card show. |
| `action` | What the player must do. See the next table. |
| `points` | Points for doing it correctly. |
| `times` | How often it must be done. Leave it out for once. |
| `after` | Steps that must come first. Leave it out if the order does not matter. |
| `critical` | `true` flags the step in red when it is missed or late. |
| `hint` | Shown in Practice while this is the next step. |
| `feedback` | Shown on the score card when the step went wrong. |

| Action | Write it as | Must match |
|---|---|---|
| Use a tool | `{ type = "UseTool", tool = "Scale", target = "ZeroKnob" }` | a tool and one of its `targets` in the same file |
| Examine | `{ type = "Examine", technique = "Palpate", tool = "Hands", target = "LowestRib" }` | same |
| Say something | `{ type = "Say", choice = "consent" }` | a line's `id` in `dialogue` |
| Fill in the worksheet | `{ type = "Answer", field = "bmi" }` | `avgWeight`, `avgHeight`, `avgWaist`, `avgHip`, `avgArm`, `bmi`, `bmiClass`, `whr` or `whrRisk` |

You can add, remove and reorder steps freely. Dialogue lines and targets that no step uses act as distractors. A **new** body point also needs a position in `src/server/World/Regions.luau`.

### A case

Copy a block in `Cases/Anthropometry.luau`, give it a new `id`, and change the values. The game picks a case at random and avoids repeating the last one.

### If you make a mistake

The game leaves out a station with a mistake and explains it in Studio's Output window, for example:

```
[Content] Checklists/Anthropometry, step "consent": after names "identiti", which is not a step
```

The checks on GitHub report the same message on each pull request.

## Change the rules

`src/shared/Config.luau` holds the station order, time limit, scoring and tolerances.

- An out-of-order step earns half its points.
- A repeated step done too few times earns a share of its points.
- A typed answer is checked against the readings the player got, not the patient's true values.
- Actions that match no step cost nothing. Set `wrongActionPenalty` to change that.

## How it works

- The client sends only what the player did. The server checks the session, timer and action, and does all scoring.
- The hall and people are built from code in `src/server/World`, so the repository has no model files.
- Checklists are in shared modules, which reach every player's device. A determined player could read them, so do not use this for a graded exam.

## Tests

```
lune run tests/run
```

The tests check the content, the scoring, and full Practice and Exam runs in which the real server and client scripts play against each other. They do not replace a playtest in Studio.
