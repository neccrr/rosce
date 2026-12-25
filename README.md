# OSCE Sim

A Roblox game for first-year medical students to practise the OSCE, a clinical skills exam. Players walk freely through a hospital, meet patients in their rooms, pick up tools and work through the examiner's checklist, in Indonesian or English.

| Room | Station | Exam time |
|---|---|---|
| 1 | Anamnesis (history taking) | 7 min |
| 2 | Alat Pelindung Diri (PPE) | 7 min |
| 3 | Pemeriksaan Fisik Thorax (chest) | 7 min |
| 4 | Pemeriksaan Fisik Abdomen | 7 min |
| 5 | Antropometri dan Status Gizi | 7 min |
| 6 | Ekstremitas Superior (upper limb) | 10 min |
| 7 | Ekstremitas Inferior (lower limb) | 10 min |
| 8 | Integrasi (history, vital signs, examination, diagnosis) | 15 min |

**Practice** shows the checklist with hints and has no timer. **Exam** visits every room in order, with a timer and no hints, then shows a full report. Only Exam scores are saved.

> The steps follow a student skills-lab checklist. The patients, their findings and the points per step are made up. Check them against your faculty's current checklist before you study from them.

## How to play

1. Pick a station from the menu or at reception, then follow the sign to the room.
2. Press **E** at the examiner to start.
3. Press **E** at the patient to talk. The patient sits, stands or lies down when you ask.
4. Pick up tools from the trolley. Choose a tool with the number keys or the bar at the bottom, then click a point on the patient. Walk around to reach the other side.
5. Wash your hands at the sink or the hand rub.
6. Fill in what you found under **Answers**, then press **Finish**.

On a phone, tap the prompts and points instead. Your avatar, movement, jumping, camera, chat, player list and the Roblox menu work as in any other Roblox game.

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
| `Checklists` | the scored steps of each station, its normal findings and its answer options |
| `Cases` | the patients: their answers, findings and measurements |
| `Common.luau` | tools, things the player can say, and steps that several stations share |
| `Places.luau` | the names of the places on the body and the equipment |
| `Reference` | nutrition tables: BMI, waist-to-hip ratio, upper arm and growth |

All text has two versions: `ID` for Indonesian and `EN` for English.

### A step

A checklist has `sections`, and each section has `steps`:

```lua
{
	id = "percuss",
	text = { ID = "Perkusi 6 titik kanan dan kiri", EN = "Percuss 6 points on each side" },
	action = { type = "UseTool", tool = "Percuss", target = { "ThoraxR1", "ThoraxL1" } },
	points = 2,
	after = { "consent", "wash" },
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
| `points` | Points for doing it correctly. Leave it out for 1. |
| `times` | How often it must be done. Leave it out for once. |
| `inOrder` | `true` if the entries of a list must be done in that order. |
| `after` | Steps that must come first. On a section, it applies to every step in it. |
| `critical` | `true` flags the step in red when it is missed or late. |
| `only` | Uses the step only in cases that list this word in `include`. |
| `hint`, `feedback` | Shown in Practice, and on the score card when the step went wrong. Without them, the game describes the action. |

| Action | Write it as |
|---|---|
| Use a tool or a technique on a place | `{ type = "UseTool", tool = "Palpate", target = "KneeFront" }` |
| Use equipment directly | `{ type = "UseTool", tool = "Hand", target = "ZeroKnob" }` |
| Wash hands, at either place | `{ type = "UseTool", target = "OwnHands" }` |
| Say something | `{ type = "Say", choice = "consent" }` |
| Put on or take off PPE | `{ type = "Equip", item = "Mask" }`, `{ type = "Remove", item = "Mask" }` |
| Test a joint | `{ type = "MoveJoint", joint = "Knee", movement = "FlexExt", style = "Active" }` |
| Fill in the answer sheet | `{ type = "Answer", field = "percussion_result" }` |

One field of an action can be a list, such as `target` above. Every entry must then be done once.

Three shortcuts save typing:

- `"greet"` in place of a step uses the step called `greet` in `Common.luau`.
- `{ use = "wash", id = "wash_end", after = { "exam_done" } }` uses it with changes.
- `{ borrow = "Thorax.percussion" }` in place of a section uses that section of another station.

A **new** place on the body also needs a name in `Places.luau` and a position in `src/shared/Body/Points.luau`.

### A case

Copy a block in the station's file in `Cases`, give it a new `id`, and change the values. A healthy patient needs no findings, because the checklist holds the normal ones. For an abnormal patient, add `findings` such as `["Percuss:ThoraxR6"]` and the matching `answers`. The game picks a case at random and avoids repeating the last one.

### If you make a mistake

The game leaves out a station with a mistake and explains it in Studio's Output window, for example:

```
[Content] Checklists/Thorax with case "thorax_01", step "consent": after names "identiti", which is not a step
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
- The hospital is built from code in `src/server/World` and the people in `src/shared/Body`, so the repository has no model files.
- Each player sees their own patient, so several players can use one room.
- Patients keep a vest and shorts on during examinations, to stay within Roblox's rules.
- Checklists are in shared modules, which reach every player's device. A determined player could read them, so do not use this for a graded exam.

## Tests

```
lune run tests/run             # everything
lune run tests/run scoring     # one file
```

The tests check the content, the scoring, every case of every station done perfectly, and full Practice and Exam runs in which the real server and client scripts play against each other through the same clicks a player makes. They do not replace a playtest in Studio.
