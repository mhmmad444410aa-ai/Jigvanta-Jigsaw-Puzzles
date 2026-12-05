extends Node2D
var app:Control
func configure(owner_app:Control):
	app=owner_app
func _draw():
	if not is_instance_valid(app): return
	var area=app.board_bounds()
	if not app.locked.is_empty() and app.locked.count(true)==app.locked.size():
		draw_texture_rect(app.tex,area,false)
		return
	draw_texture_rect(app.wood_texture,area,false,Color("f0d9b7"))
	if app.preview_on: draw_texture_rect(app.tex,area,false,Color(1,1,1,0.48))
	for i in range(app.paths.size()):
		var p=PackedVector2Array()
		for v in app.paths[i]: p.append(v+app.target(i))
		p.append(p[0])
		draw_polyline(p,Color(0.32,0.24,0.17,0.38),0.65,true)
