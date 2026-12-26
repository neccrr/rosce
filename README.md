# OSCE Sim

A Roblox hospital simulator for medical students, in Indonesian or English. Players walk through one hospital with their own avatar.

- **Hospital shifts** are the main game: see random patients in five departments, decide which tests to order, diagnose, treat, and earn XP and coins.
- **Mode Akademik / OSCE** is behind a button in the menu: work through the examiner's checklist in eight rooms, as practice or as a timed exam.

> For simulation and education only. It does not replace professional medical advice.

## Hospital shifts

Pick a department and a shift in the menu, then press **Mulai Shift**.

| Department | Opens at | Patients |
|---|---|---|
| Lung and TB | Koas | TB in adults and children, rifampicin-resistant TB, TB with heavy bleeding, pneumonia, influenza, bronchitis, asthma, suspected tumour |
| Tropical and infectious | Koas | Dengue, malaria, typhoid, leptospirosis, gastroenteritis with dehydration |
| Internal medicine and cardiology | Dokter Umum, 1,000 XP | STEMI, hypertensive emergency, diabetic ketoacidosis, reflux, appendicitis |
| Orthopaedics and children | Dokter Umum, 1,000 XP | Ankle fracture or sprain, knee osteoarthritis, febrile seizure, stunting |
| Neurology | Spesialis, 4,000 XP | Stroke, tension headache, migraine, BPPV |

In Studio every department is open. Set `openAllInStudio` to `false` in `ClinicConfig.luau` to test the ranks.

| Shift | Patients | Pressure |
|---|---|---|
| Morning | 5 | No timer, no emergencies |
| Emergency | 5, more of them urgent | 5 minutes per patient |
| Endless | Until 3 are not treated correctly | No timer |

1. Press **E** at the waiting patient in reception. The patient gets up and walks to the exam room, and later to each test, where everyone on the server can see them.
2. If the tablet shows the red PPE banner, put on N95, face shield and gloves in the PPE room. Everyone sees them on your avatar.
3. Ask questions in the exam room and order from seven tests: vital signs, physical examination or CT, blood, glucose, ECG, X-ray and sputum. Do each one in its room.
4. Choose the diagnosis and the treatment. The list starts with the patient's department, and you can search or show the others.
5. Fill in the plan if the treatment has one: TB tablets, fluid or paracetamol by weight, or the emergency steps.
6. Take the PPE off in the right order, then read the patient's summary.

A glowing path runs along the floor to your next stop, through the doors, with a marker that shows the distance in studs. Both fade when you arrive.

A patient who may have airborne TB takes six stages, and the others take four. A report card with a grade from S to C closes the shift. XP leads from Koas to Dokter Umum, Spesialis and Kepala Rumah Sakit.

### Play together

Press **Gabung Tim** in the menu to help in another player's shift, up to four in a team. The player who started the shift is the doctor and decides the diagnosis and treatment. The others are nurses: they can ask questions, order and do tests, and prepare the plan. When at least two people helped a patient, everyone gets 20% more XP and coins.

### Your room, case book and sound

- **Ruangku:** claim one of the eight exam rooms. Your name goes on the door, and your decorations appear in it. The 20 decorations cost 40 to 600 coins and stay yours. The room itself is free again when you leave.
- **Buku Kasus:** each condition you treat correctly opens a page with its key questions, tests, treatment and lesson, and your best result.
- **Pengaturan:** sliders for the master volume, the effects, and the ambience and music; graphics (High or Mobile Saver); the path on the floor; and the language. All of them are saved. Phones and tablets start with Mobile Saver.

## OSCE stations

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

### How to play a station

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

To save scores and progress, publish the place, then turn on **Enable Studio Access to API Services** in the experience's security settings. Without it the game still works, but scores last only until you leave.

## Set up Rojo

Use this if you want edits to appear in Studio as you make them.

1. Install [Rokit](https://github.com/rojo-rbx/rokit), which manages the tool versions.
2. In this folder, run `rokit install`. It installs the versions listed in `rokit.toml`.
3. Run `rojo plugin install` once to add the Rojo plugin to Studio.
4. Run `rojo serve`.
5. In Studio, open an empty Baseplate, delete the Baseplate and SpawnLocation parts, open the Rojo plugin and press **Connect**.

To build a place file instead, run `rojo build -o OSCESim.rbxl`.

## Edit the OSCE checklists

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

## Edit the hospital

| File | Holds |
|---|---|
| `src/shared/Content/Clinic/Cases` | the patients, one file per department: complaints, answers, readings, right diagnosis and treatment, lesson |
| `src/shared/Content/Clinic/CaseTypes.luau` | every field a patient can have |
| `src/shared/Content/Clinic/Choices.luau` | the departments, questions, tests, diagnoses, treatments and emergency steps a player can pick |
| `src/shared/Clinic/ClinicConfig.luau` | patients per shift, timer, points, XP, coins, grades, ranks and the rank that opens each department |
| `src/shared/Clinic/Dosing.luau` | TB tablets per weight band, and the fluid and paracetamol plans per kg |
| `src/shared/Content/Decor.luau` | the decorations and their prices |
| `src/shared/UI/Icons.luau` | the icons |
| `src/shared/UI/Sounds.luau` | the sounds note by note, the music and the starting volumes |
| `src/server/World/LightingRig.luau` | daylight, air, colours, glow, and the lamps of each zone |
| `src/server/World/Architecture.luau` | walls, glass, windows, door frames, lamps, seats, plants and palms |
| `src/shared/Body/Layout.luau`, `src/shared/Clinic/ClinicLayout.luau` | where the atrium, the wings and each room are |
| `src/server/World/Hospital.luau` | the walls, the wings and the corridor posters |
| `src/server/World/Atrium.luau` | reception, seats, pharmacy window, top doctors and signs |
| `src/server/World/Emergency.luau`, `src/server/World/Exterior.luau` | the emergency bay, and everything outside |
| `src/shared/Body/Build.luau` | the colours of the hospital and the material of each colour |
| `src/client/Controllers/WayfinderController.luau` | the glowing path and its marker |
| `src/shared/Gear/GearCatalog.luau` | the coat, badge and PPE worn on the avatar |

To add a patient, copy a block in the department's file, give it a new `id`, and change its values. Lists such as `complaints` can hold several versions, and the game picks one. `needs` are the tests that earn points, `useful` ones are free to order, and any other test costs points.

### Icons

`Icons.new("wind", 24, color)` draws an icon. Until its picture has loaded, or if Roblox can't load it, a two-letter badge shows instead, so an icon is never blank. To use your own picture, change the entry in `registry`.

The pictures are [Lucide](https://lucide.dev) icons (ISC licence), from the sprite sheets that [Latte Softworks](https://github.com/latte-soft/lucide-roblox) uploaded to Roblox (MIT licence).

### Your own 3D gear

The game builds the coat and PPE from simple parts. To use meshes instead, make a folder `Assets/Gear` in ReplicatedStorage and put an `Accessory` in it named `Coat`, `N95`, `FaceShield` or `Gloves`. The `Accessory` needs a `Handle` with the attachment it hangs from. The game then uses it for that item and keeps the built version for the rest. The name badge is always added.

### Your own hospital models

Each prop comes from the best source there is: your model, then a mesh from the Creator Store, then a version built from parts. The game never waits for a mesh, and keeps the built version if one does not load.

To use your own model, make a folder `Assets/Hospital` in ReplicatedStorage and put a `Model` in it with one of these names. The game scales it to fit the box, stands it on the floor and removes any scripts in it.

| Name | Box (studs) | A free model that fits |
|---|---|---|
| `Plant` | 3.4 × 5 × 3.4 | [Potted Plant](https://create.roblox.com/store/asset/8704290264) by d_ytme |
| `PalmTree` | 11 × 15 × 11 | [Palm Tree (Realistic)](https://create.roblox.com/store/asset/10562894034) by natty_buggg |
| `WaterCooler` | 1.5 × 4.7 × 1.5 | [Water cooler](https://create.roblox.com/store/asset/8512549407) by SamvelGamersYT |
| `WaitingBench` | length of the bench × 3.4 × 2.4 | [Hospital Waiting Chairs](https://create.roblox.com/store/asset/1431897996) by Cake_Boy22 |
| `ReceptionDesk` | 16 × 3.8 × 4.4 | [Curved Reception Desk](https://create.roblox.com/store/asset/8367954223) by Lumedal |
| `Ambulance` | 8 × 9 × 19 | [Ambulance](https://create.roblox.com/store/asset/16626708100) by MrPaul_Superstar |
| `Stretcher` | 3.6 × 4 × 7.6 | [Hospital Stretcher Mesh](https://create.roblox.com/store/asset/18659872391) by pizzafriday17 |

If a model faces the wrong way, give it a number attribute `Turn` with the degrees to turn it, such as 90.

`AssetRegistry` lists every asset the building uses and where it was found. The floor, wall, wood and ceiling pictures are material variants in `src/materials`, because Roblox does not let scripts set them.

### Your own patients and sounds

- **Patients:** put R15 models named `Man`, `Woman` or `Child` in `Assets/Patients` in ReplicatedStorage. Without them, the game builds its own.
- **Sounds:** the short sounds come with Roblox. Put your own asset ids in `Sounds.luau`. Roblox plays a sound only if it is shared with your experience. A built-in sound that does not load is tried as `.mp3`, `.wav` and `.ogg`.

### Clinical sources

- Adult tablets per weight (4FDC 150/75/400/275): [PMC7038290](https://pmc.ncbi.nlm.nih.gov/articles/PMC7038290/table/T4)
- Child tablets per weight (75/50/150): [Alomedika](https://alomedika.com/penyakit/kesehatan-anak/tuberkulosis-paru-pada-anak/penatalaksanaan)
- When to suspect TB, and TB with rifampicin resistance: [Kemenkes technical guide, 2025](https://p2.kemkes.go.id/wp-content/uploads/2025/12/Buku-Petunjuk-Teknis-Penatalaksanaan-Tuberkulosis-Sensitif-Obat-di-Indonesia_FINAL.pdf)
- TCM as the main diagnostic test: [Kemenkes](https://jdih.kemkes.go.id/common/dokumen/2025sepp348.pdf)
- Order of putting PPE on and taking it off: [CDC](https://www.cdc.gov/infection-control/hcp/isolation-precautions/appendix-a-figure.html)

- Dengue with warning signs, 5-7 mL/kg/hour: [Kemenkes](https://keslan.kemkes.go.id/unduhan/fileunduhan_1610413358_685089.pdf). [MSF](https://medicalguidelines.msf.org/en/viewport/CG/english/dengue-16690007.html) and the [CDC](https://cdc.gov/dengue/media/pdfs/342849-A_Dengue_PocketGuide_UPDATE_2024.pdf) start at other rates.
- Malaria: [Alomedika, after KMK 556/2019](https://general.alomedika.com/penyakit/penyakit-infeksi/malaria/penatalaksanaan). Typhoid and leptospirosis: [MSF](https://medicalguidelines.msf.org/en/viewport/CG/english/enteric-typhoid-and-paratyphoid-fevers-16689926.html), [MSF](https://medicalguidelines.msf.org/en/viewport/CG/english/leptospirosis-16689941.html)
- Oral rehydration, 75 mL/kg: [MSF](https://medicalguidelines.msf.org/en/viewport/CHOL/english/5-4-some-dehydration-32409711.html), [Alomedika](https://www.alomedika.com/obat/larutan-elektrolit-dan-nutrisi/oral/larutan-rehidrasi-oral/indikasi-dan-dosis). Zinc: [WHO](https://www.who.int/tools/elena/bbc/zinc-diarrhoea)
- Paracetamol for a febrile seizure, 10-15 mg/kg: [Alomedika](https://alomedika.com/penyakit/kesehatan-anak/kejang-demam/penatalaksanaan)
- STEMI: [ESC](https://escardio.org/The-ESC/Press-Office/Press-releases/esc-guidelines-on-st-segment-elevation-myocardial-infarction-published-today). Hypertensive emergency: [MSD Manual](https://www.msdmanuals.com/professional/cardiovascular-disorders/hypertension/hypertensive-emergencies). Diabetic ketoacidosis: [CCJM](https://www.ccjm.org/content/92/3/152)
- Stroke: [ACC summary](https://www.acc.org/latest-in-cardiology/ten-points-to-remember/2019/11/06/15/31/guidelines-for-the-early-management-of-ais), [blood pressure](https://pmc.ncbi.nlm.nih.gov/articles/PMC4196458). Headache: [NICE CG150](https://nice.org.uk/guidance/cg150/chapter/1-Guidance). BPPV: [AAO-HNS](https://bulletin.entnet.org/article/clinical-practice-guidelinebenign-paroxysmal-positional-vertigo-update)
- Ankle: [Ottawa rules](https://aci.health.nsw.gov.au/ecat/appendices/ottawa-ankle-adult). Osteoarthritis: [NICE NG226](https://www.nice.org.uk/guidance/NG226/chapter/recommendations). Stunting: [Kemenkes](https://keslan.kemkes.go.id/unduhan/fileunduhan_1673400525_335399.pdf)

Still to check with your faculty before students use the game:

- The TB dose tables have not been compared with the ones in the 2025 Kemenkes guide.
- The appendicitis, reflux and non-TB lung cases were written from general knowledge, without a source.
- Patients, their readings and the points are made up. ECGs and films are simplified drawings.

## Change the OSCE rules

`src/shared/Config.luau` holds the station order, time limit, scoring and tolerances.

- An out-of-order step earns half its points.
- A repeated step done too few times earns a share of its points.
- A typed answer is checked against the readings the player got, not the patient's true values.
- Actions that match no step cost nothing. Set `wrongActionPenalty` to change that.

## How it works

- The client sends only what the player did. The server checks the session, timer and action, and does all scoring.
- The hospital is built from code in `src/server/World` and the people in `src/shared/Body`, so the repository has no model files.
- In the OSCE stations each player sees their own patient, so several players can use one room. In hospital shifts the patients are shared: the server decides where each one walks, and every player's device plays the same walk.
- Patients keep a vest and shorts on during examinations, to stay within Roblox's rules.
- Checklists are in shared modules, which reach every player's device. A determined player could read them, so do not use this for a graded exam.

- `src/shared/Clinic/ShiftMachine.luau` is the one state machine for hospital shifts. The server runs it and sends a snapshot, and the HUD, tablet and report only draw that snapshot.
- The coat, badge and PPE are welded on top of the player's own avatar. The game never changes the avatar's hair, face, clothes or body.
- Progress is saved as small changes to what is stored, never as a full copy, so a failed load cannot wipe a player's XP, coins or decorations.
- `src/client/UI/UITheme.luau` holds the colours, fonts, corners, shadows and animations of every panel.

## Tests

```
lune run tests/run             # everything
lune run tests/run scoring     # one file
```

The tests check the content, the scoring, every case of every station done perfectly, and full hospital shifts, Practice and Exam runs in which the real server and client scripts play against each other through the same clicks a player makes. They do not replace a playtest in Studio.
