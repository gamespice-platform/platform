class_name GSPlatformPlayer
extends GSSimPlatformPlayer

## Everything the platform knows about one connected person, in one place.
##
## [b]Three addons answer three different questions and none of them knows about the
## others.[/b] GameSpice Auth says who this is; GameSpice User says what we know about them;
## GameSpice User Avatar says what they look like. That independence is deliberate — each
## works without the other two — and the cost is that nothing holds the whole picture.
## This does.
##
## The join order is not arbitrary and is the thing most easily got wrong:
##
## [codeblock]
## identity.uid          "backbone:acc-1"    global, never shown to a server
##      -> profile.user_key  "Zm9vYmFy..."  scoped, what everything else keys on
##      -> avatar under the SAME scoped key
## [/codeblock]
##
## Keying the avatar on [code]identity.uid[/code] instead would work perfectly in
## testing and quietly hand every server operator a global identifier — which is the
## exact thing GameSpice User's scoping exists to prevent. [GSPlatform] is the only place
## that translation happens.

## How far admission got.
enum Stage {
	## Nothing has happened yet.
	NEW,
	## GameSpice Auth vouched for them.
	AUTHENTICATED,
	## GameSpice User resolved or created a profile.
	PROFILED,
	## GameSpice User Avatar resolved an avatar.
	DRESSED,
	## Everything resolved and the player may enter the world.
	READY,
	## Admission stopped. See [member refusal].
	REFUSED,
}

## Whatever GameSpice Auth produced. Duck-typed: uid, display_name, is_guest.
##
## Deliberately [Object] rather than [code]GSAuthIdentity[/code]: GameSpice Platform runs
## on a server with no GameSpice Auth installed too, where GameSpice Server supplies its own
## guest identity with the same three fields.
var identity: Object = null

## The profile, when GameSpice User is installed.
var profile: GSUserProfile = null

## The avatar, when GameSpice User Avatar is installed.
var avatar: GSAvatar = null

## What this player is allowed to wear.
var entitlements: GSAvatarEntitlements = null

var stage: Stage = Stage.NEW

## Why admission stopped, when [member stage] is [constant Stage.REFUSED].
var refusal: GSError = null

## Whether the player still has to go through first-time setup.
##
## [b]The one thing the platform flow branches on.[/b] Signed in but no avatar means
## the editor opens before they spawn; see [GSPlatform.needs_onboarding].
var needs_onboarding: bool = false

## Set when the profile came back as a session-only stand-in because the store could
## not answer. Nothing here may be persisted.
var degraded: bool = false

## Unix seconds admission started.
var admitted_at: int = 0

## Free-form space for a game's own per-player platform state.
var data: Dictionary = {}


static func for_identity(p_identity: Object) -> GSPlatformPlayer:
	var player := GSPlatformPlayer.new()
	player.identity = p_identity
	player.stage = Stage.AUTHENTICATED if p_identity != null else Stage.NEW
	player.admitted_at = int(Time.get_unix_time_from_system())
	return player


## The scoped id everything below GameSpice Auth keys on.
##
## The account id GameSpice Auth issued. Global, and it must not leave this object.
##
func refuse(error: GSError) -> void:
	stage = Stage.REFUSED
	refusal = error


## What another player is allowed to see about this one.
##
## Preferences and the account id are absent by construction. A scoreboard needs a
## name and an avatar digest; anything more is a leak that is very hard to notice,
## because it looks like a working scoreboard.
func to_public_dict() -> Dictionary:
	return {
		"key": key(),
		"name": display_name(),
		"avatar": avatar.digest() if avatar != null else "",
	}


func stage_name() -> String:
	return Stage.keys()[stage]


func describe() -> Dictionary:
	return {
		"stage": stage_name(),
		"key": key() if key() != "" else "<unresolved>",
		"name": display_name(),
		"guest": is_guest(),
		"avatar": avatar.digest() if avatar != null else "<none>",
		"onboarding": needs_onboarding,
		"degraded": degraded,
		"refusal": str(refusal) if refusal != null else "",
	}


func _to_string() -> String:
	return "GSPlatformPlayer(%s '%s' %s)" % [
		key() if key() != "" else "?", display_name(), stage_name()
	]
