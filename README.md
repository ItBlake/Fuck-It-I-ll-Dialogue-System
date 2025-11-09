# Fuck It I’ll Dialogue System

A lightweight, JSON-driven dialogue system for **Godot 4.4** with optional branching, variable tracking, portrait management, and typewriter-style text effects. Built to be drag-and-drop simple, but flexible enough for quest logic, conditional dialogue, and narrative scripting.

---

## 🎬 Overview

**Fuck It I’ll Dialogue System** is designed for creators who just want dialogue *to work* — no fuss, no 20-step tutorials.
It supports:

* Speaker portraits (640x640)
* Branching options (A/B/C)
* Global and local dialogue variables
* Conditional jumps and quest updates
* Plug-and-play integration with the [Simple Type Writer](https://github.com/Pignomaster/simple-type-writer) plugin
* Easy JSON-based dialogue files
* Global manager with signals for game logic integration

---

## 🧩 Installation

1. Clone or download this repo into your project’s `addons/` folder.

   ```
   res://addons/Fuck It I'll Dialogue System/
   ```

2. Make sure you have the [Simple Type Writer](https://github.com/Pignomaster/simple-type-writer) plugin installed.

   * You can install it via GitHub or directly from Godot’s **AssetLib**.
   * The dialogue text uses it for smooth typewriter effects.

3. Add the **DialogBox** scene to your player scene:

   * Open your player scene.
   * Create a `CanvasLayer` (if you don’t already have one).
   * **Drag and drop** `dialogbox.tscn` into the CanvasLayer as a child.

4. Add `dialogue_manager.gd` as a **global autoload** (singleton):

   * Project → Project Settings → Autoload
   * Path: `res://addons/Fuck It I'll Dialogue System/dialogue_manager.gd`
   * Name: `DialogueManager`
   * Press **Add**

---

## 🚀 Basic Usage

Start a dialogue with one simple call:

```gdscript
DialogueManager.start("res://dialogues/levels/developer/stan_first_dev_quest_start.json")
```

That’s it. The system handles the rest:

* Displays the dialogue box
* Shows the speaker portrait
* Types text using the typewriter plugin
* Handles branching options (A/B/C)
* Updates variables or quests defined in the dialogue file

When the dialogue ends, the `dialogue_finished` signal is emitted.

---

## 🧠 Example Interaction Script

```gdscript
extends CharacterBody3D

func interact() -> void:
	print(DialogueManager.get_var("given_stan_dev_quest"))
	if not DialogueManager.get_var("given_stan_dev_quest"):
		DialogueManager.start("res://dialogues/levels/developer/stan_first_dev_quest_start.json")
	else:
		DialogueManager.start("res://dialogues/levels/developer/stan_first_dev_quest_spoken_no_book.json")
```

> Note: You can handle variable-based logic **directly inside your JSON dialogue**, using `jump_if` or `set_var`, so you don’t always need `if` statements in GDScript.

---

## 📜 Dialogue File Format

Dialogue files are written in JSON arrays. Each entry is one line of dialogue.

### 🧍 Basic Example

```json
[
  { "speaker": "stan", "text": "Dipper! Go hang these signs up in the forest. I'd do it but I don't want to." },
  { "speaker": "dipper", "text": "What? Why can't Mabel do it?" },
  { "speaker": "stan", "text": "Dipper... I don't know." },
  { "speaker": "stan", "text": "She said something about a unicorn, and round two." },
  { "speaker": "stan", "text": "Do a good job and I will maybe, possibly, probably not give you $10", "set_var": { "given_stan_dev_quest": true }, "jump": "end" }
]
```

---

## 🧩 Features

### 1. **Branching Choices**

Supports multiple choice dialogue (up to A/B/C).

```json
{
  "speaker": "stan",
  "text": "Choose wisely.",
  "optionA": { "text": "Option A", "jump": "after_choice_a" },
  "optionB": { "text": "Option B", "jump": "after_choice_b" },
  "optionC": { "text": "Option C", "jump": "after_choice_c" }
}
```

The `{picked_option}` placeholder will be replaced with the player’s chosen text in later lines.

```json
{ "id": "after_choice_a", "speaker": "dipper", "text": "I choose, {picked_option}." }
```

---

### 2. **Variables**

You can set variables from within the dialogue and check them later.

```json
{ "speaker": "stan", "text": "Fine, take the job.", "set_var": { "accepted_quest": true } }
```

Check in code:

```gdscript
if DialogueManager.get_var("accepted_quest"):
	print("Quest accepted!")
```

Or use them directly in dialogue logic:

```json
{
  "jump_if": {
    "has_book": "branch_with_book",
    "default": "branch_without_book"
  }
}
```

---

### 3. **Conditional Jumps**

Redirect the story based on variables, without touching GDScript.

```json
{
  "speaker": "stan",
  "text": "Did you bring the book?",
  "jump_if": {
    "has_book": "reward_scene",
    "default": "scold_scene"
  }
}
```

---

### 4. **Quest Updates**

Emit structured quest updates that your game can listen for.

```json
{ "quest_update": { "forest_signs": "started" } }
```

In code:

```gdscript
DialogueManager.connect("quest_update", _on_quest_update)

func _on_quest_update(quest, update):
	print("Quest", quest, "was", update)
```

---

### 5. **Jumping & Ending**

You can jump to any ID or end the dialogue early.

```json
{ "jump": "after_intro" }
{ "jump": "end" }
```

Every line with an `"id"` can be jumped to.

---

## 💬 Portraits

Portraits are linked in the **DialogBox** inspector.
Each portrait resource has:

* `name` (speaker name in JSON)
* `texture` (the portrait image)

Example JSON:

```json
{ "speaker": "stan", "text": "This is my line." }
```

If `"stan"` matches a portrait resource name, the system automatically shows their image.

---

## ⚡ Signals

| Signal                         | Description                        |
| ------------------------------ | ---------------------------------- |
| `dialogue_started`             | Emitted when dialogue begins       |
| `dialogue_finished`            | Emitted when dialogue ends         |
| `var_updated(variable, value)` | Emitted when a variable changes    |
| `quest_update(quest, update)`  | Emitted when a quest update occurs |

---

## 🔧 Advanced Features Summary

| Feature          | JSON Key                              | Description                     |
| ---------------- | ------------------------------------- | ------------------------------- |
| Speaker          | `"speaker"`                           | Displays name & portrait        |
| Text             | `"text"`                              | The line to display             |
| Jump             | `"jump"`                              | Jump to ID or `"end"`           |
| Conditional Jump | `"jump_if"`                           | Branch based on variable        |
| Options          | `"optionA"`, `"optionB"`, `"optionC"` | Branching dialogue choices      |
| Variable Set     | `"set_var"`                           | Store a variable                |
| Quest Update     | `"quest_update"`                      | Trigger a quest signal          |
| IDs              | `"id"`                                | Label lines for jumps           |
| Placeholder      | `{picked_option}`                     | Inserts last chosen option text |

---

## 🧱 Example Dialogue

```json
[
  { "id": "start", "speaker": "stan", "text": "This is my first line." },
  { "speaker": "dipper", "text": "No way, me too!" },
  {
    "speaker": "stan",
    "text": "Choose wisely.",
    "optionA": { "text": "Option A", "jump": "after_choice_a" },
    "optionB": { "text": "Option B", "jump": "after_choice_b" },
    "optionC": { "text": "Option C", "jump": "after_choice_c" }
  },
  {
    "id": "after_choice_a",
    "speaker": "dipper",
    "text": "I choose, {picked_option}.",
    "set_var": { "met_stan": true },
    "jump": "end"
  },
  {
    "id": "after_choice_b",
    "speaker": "dipper",
    "text": "I choose, {picked_option}.",
    "set_var": { "met_stan": true },
    "jump": "end"
  },
  {
    "id": "after_choice_c",
    "speaker": "dipper",
    "text": "I choose, {picked_option}.",
    "set_var": { "met_stan": true },
    "jump": "end"
  }
]
```

---

## 🧰 Credits

* **Dialogue System:** Made by someone who was tired of overcomplicated systems.
* **Typewriter Effect:** [Simple Type Writer](https://github.com/Pignomaster/simple-type-writer) by Pignomaster.

---

## 🧨 License

Use it. Break it. Improve it. Credit optional but appreciated.
Just don’t sell it as your own.

---
