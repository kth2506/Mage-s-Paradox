extends RefCounted



func arrangements(left: Array) -> Array:
	if left.is_empty(): return [[]]
	var result: = []
	var seen: = []
	for el in left:
		if el in seen: continue
		seen.append(el)
		var rest: = left.duplicate()
		rest.erase(el)
		for tail in arrangements(rest): result.append([el] + tail)
	return result

func can_open(g) -> bool:
	return g.replay_id < 0 and g.run_slot_cap == 4 and g.spells.size() == 4

func plan(g, id: int) -> Dictionary:
	if id not in g.ACTIVE_ULTIMATES or not can_open(g): return {}
	var best: = {}
	var copies: Array = g.guidebook.gaps(g, id, [])
	for layout in arrangements(copies):
		var changes: = []
		for i in 4:
			if layout[i] != g.spells[i].element: changes.append(i)
		if not best.is_empty() and changes.size() > best.changed.size(): continue
		var spells: Array = g.spells.duplicate()
		var paid: = 0
		var lost: = 0
		var ranks: = 0
		var reset: = false
		for n in changes.size():
			var i: int = changes[n]
			var old: Dictionary = g.spells[i]
			var next: Dictionary = g.reforged_spell(old, layout[i], old.shape)
			spells[i] = next
			paid += g.reforge_price(n)
			lost += g.spell_supports(old).size() - g.spell_supports(next).size()
			ranks += old.power - next.power
			for key in ["impact_rank", "size_bonus", "shot_bonus", "pierce_bonus", "attunement"]:
				if old.get(key, 0) > 0: reset = true
		var need: int = g.fusion_progress(id, spells, g.mastery(spells)).levels
		if not best.is_empty() and changes.size() == best.changed.size():
			if need > best.need: continue
			if need == best.need and (lost > best.lost or (lost == best.lost and ranks >= best.ranks)): continue
		best = {"id": id, "spells": spells, "changed": changes, "price": paid, "need": need, "lost": lost, "ranks": ranks, "reset": reset}
	return best

var selected: = -1

func open(g):
	if g.state != "reforge_slot" or not can_open(g): return
	selected = -1
	g.reforge_cache.clear()
	for id in g.ACTIVE_ULTIMATES: g.reforge_cache[id] = plan(g, id)
	g.state = "reforge_recipe"

func preview(g, i: int):
	if g.state != "reforge_recipe" or i < 0 or i >= g.ACTIVE_ULTIMATES.size(): return
	var id: int = g.ACTIVE_ULTIMATES[i]
	if not g.reforge_cache.has(id) or g.reforge_cache[id].changed.is_empty(): return
	selected = id
	g.state = "reforge_confirm"

func buy(g):
	if g.state != "reforge_confirm" or not g.reforge_cache.has(selected): return

	var order: = plan(g, selected)
	if order.is_empty() or order.changed.is_empty() or order.price > g.gold: return
	if order != g.reforge_cache[selected]: return
	for slot in order.changed:
		g.spells[slot] = order.spells[slot]
		g.reconcile_training(slot)
	g.reforge_target = selected if order.need > 0 else -1
	g.tracked_recipe = g.reforge_target
	if order.need == 0 and selected not in g.fused_ults: g.awaken_ultimate(selected)
	g.ready_recipes_only = false
	g.recipe_filter = -1
	g.finish_reforge(order.price, order.changed.size())
	selected = -1

func handle(g, event) -> bool:
	if g.state == "reforge_slot":
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
			open(g)
			return true
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and g.reforge_view.BY_RECIPE.has_point(g.make_input_local(event).position):
			open(g)
			return true
		return false
	if g.state not in ["reforge_recipe", "reforge_confirm"]: return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE: g.reforge_back()
		elif g.state == "reforge_recipe":
			if event.keycode == KEY_TAB: g.reforge_back()
			elif event.keycode >= KEY_0 and event.keycode <= KEY_9: preview(g, posmod(event.keycode - KEY_1, 10))
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var p: Vector2 = g.make_input_local(event).position
		if g.sanctuary.BACK.has_point(p): g.reforge_back()
		elif g.state == "reforge_confirm":
			if g.reforge_view.CONFIRM.has_point(p) and not event.double_click: buy(g)
		else:
			for i in g.ACTIVE_ULTIMATES.size():
				if g.reforge_view.recipe_rect(i).has_point(p):
					preview(g, i)
					break
	return true
