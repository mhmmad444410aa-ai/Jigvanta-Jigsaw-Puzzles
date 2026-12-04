extends RefCounted

static func draw_frame(canvas:CanvasItem,rect:Rect2):
	var st=StyleBoxFlat.new()
	st.bg_color=Color("b27b45")
	st.set_corner_radius_all(20)
	st.set_border_width_all(5)
	st.border_color=Color("f0cc98")
	st.shadow_color=Color(0,0,0,0.55)
	st.shadow_size=12
	st.shadow_offset=Vector2(0,8)
	canvas.draw_style_box(st,rect)
	var inner=StyleBoxFlat.new()
	inner.bg_color=Color("774b2a")
	inner.set_corner_radius_all(11)
	inner.set_border_width_all(2)
	inner.border_color=Color("f2d3a1")
	canvas.draw_style_box(inner,rect.grow(-9))
static func paint(canvas: CanvasItem, app: Control):
	for y in range(0,1280,8):
		canvas.draw_rect(Rect2(0,y,720,8),Color("63776a").lerp(Color("263d35"),float(y)/1280.0))
	if app.screen=="game":
		draw_frame(canvas,Rect2(app.origin-Vector2(19,19),Vector2(app.cols,app.rows)*app.cell+Vector2(38,38)))
		canvas.draw_texture_rect(app.wood_texture,Rect2(app.origin,Vector2(app.cols,app.rows)*app.cell),false)
		if app.preview_on: canvas.draw_texture_rect(app.tex,Rect2(app.origin,Vector2(app.cols,app.rows)*app.cell),false,Color(1,1,1,0.16))
		draw_frame(canvas,Rect2(24,756,672,368))
		canvas.draw_texture_rect(app.wood_texture,Rect2(38,770,644,340),false,Color(0.95,0.88,0.78))
		for i in range(app.paths.size()):
			var p=PackedVector2Array()
			for v in app.paths[i]: p.append(v+app.target(i))
			p.append(p[0]); canvas.draw_polyline(p,Color("71563e"),1.0,true)
