extends RefCounted

## The site's `builtin` avatar as a schema, for a game with none of its own: face, top and legs,
## each one of the eighteen skins `skin-a` to `skin-r`, so a member's document is kept as written.

const ID := &"builtin"
const SLOTS: Array[StringName] = [&"face", &"top", &"legs"]
const SKINS := "abcdefghijklmnopqr"


static func schema() -> GSAvatarSchema:
	var out := GSAvatarSchema.new()
	out.id = ID
	# The site manifest's version (website-city types/avatar/builtin.ts).
	out.version = 2
	for slot_id: StringName in SLOTS:
		out.slots.append(GSAvatarSlot.make(slot_id, true, StringName("%s.skin-a" % slot_id)))
		for letter: String in SKINS:
			out.parts.append(GSAvatarPart.make(StringName("%s.skin-%s" % [slot_id, letter]), slot_id, true))
	return out
