class_name HitEffect
extends Resource
## Something extra that happens when an attack hits: a debuff, ignite, slow, and so on.
## Weapons (WeaponData.hit_effects) and projectiles (ProjectileData.effects) hold lists of these.
## Subclass and override applyHit. None exist yet; this is the extension point.


func applyHit(_target: Enemy, _damage: float, _source: Weapon) -> void:
	pass
