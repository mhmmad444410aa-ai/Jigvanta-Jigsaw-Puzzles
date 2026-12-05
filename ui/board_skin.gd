extends RefCounted

static func frame(canvas:CanvasItem,rect:Rect2,wood:Texture2D,tray:bool):
	var rim=StyleBoxFlat.new()
	rim.bg_color=Color("865638")
	rim.set_corner_radius_all(17)
	rim.set_border_width_all(2)
	rim.border_color=Color("d7aa70")
	rim.shadow_color=Color(0.15,0.10,0.06,0.30)
	rim.shadow_size=9
	rim.shadow_offset=Vector2(0,6)
	canvas.draw_style_box(rim,rect)
	var rail=rect.grow(-5)
	var thickness:float=9.0
	var tint=Color("caa274") if tray else Color("f0d1a3")
	for segment in [Rect2(rail.position,Vector2(rail.size.x,thickness)),Rect2(rail.position+Vector2(0,rail.size.y-thickness),Vector2(rail.size.x,thickness)),Rect2(rail.position+Vector2(0,thickness),Vector2(thickness,rail.size.y-thickness*2)),Rect2(rail.position+Vector2(rail.size.x-thickness,thickness),Vector2(thickness,rail.size.y-thickness*2))]:
		canvas.draw_texture_rect(wood,segment,false,tint)
	var inset=rect.grow(-15)
	canvas.draw_rect(inset,Color("523b2a") if tray else Color("aa7e51"))
	canvas.draw_line(inset.position,inset.position+Vector2(inset.size.x,0),Color("4f3825"),3,true)
	canvas.draw_line(inset.position,inset.position+Vector2(0,inset.size.y),Color("4f3825"),3,true)
	canvas.draw_line(inset.end-Vector2(inset.size.x,0),inset.end,Color("e9c28c"),2,true)
	canvas.draw_line(inset.end-Vector2(0,inset.size.y),inset.end,Color("e9c28c"),2,true)

static func paint(canvas:CanvasItem,app:Control):
	var viewport_size:Vector2=app.get_viewport_rect().size
	var extent=Rect2(-app.position,viewport_size)
	canvas.draw_rect(extent,Color("eee5d3") if app.screen in ["home","gallery","difficulty","victory","game"] else Color("243b35"))
	if app.screen!="game":
		if app.screen in ["home","gallery","difficulty","victory"]: canvas.draw_rect(Rect2(-app.position,Vector2(viewport_size.x,app.position.y+116)),Color("243b35"))
		for y in range(0,1280,8):
			canvas.draw_rect(Rect2(0,y,720,8),Color("63776a").lerp(Color("263d35"),float(y)/1280.0))
		return
	for y in range(0,1280+int(app.layout_extra),8):
		canvas.draw_rect(Rect2(0,y,720,8),Color("f1e9d8").lerp(Color("d8c7a9"),float(y)/1280.0))
	canvas.draw_rect(Rect2(0,0,720,192),Color("243b35"))
	canvas.draw_rect(Rect2(0,190,720,2),Color("c6a16b"))
	var area=Rect2(app.origin,Vector2(app.cols,app.rows)*app.cell)
	frame(canvas,area.grow(19),app.wood_texture,false)
	canvas.draw_texture_rect(app.wood_texture,area,false,Color("f0d9b7"))
	if app.preview_on: canvas.draw_texture_rect(app.tex,area,false,Color(1,1,1,0.48))
	for i in range(app.paths.size()):
		var p=PackedVector2Array()
		for v in app.paths[i]: p.append(v+app.target(i))
		p.append(p[0])
		canvas.draw_polyline(p,Color(0.32,0.24,0.17,0.42),0.65,true)
	frame(canvas,Rect2(24,756+app.layout_extra*0.48,672,368+app.layout_extra*0.52),app.wood_texture,true)
	canvas.draw_texture_rect(app.wood_texture,Rect2(40,772+app.layout_extra*0.48,640,336+app.layout_extra*0.52),false,Color("c8ac87"))
	canvas.draw_rect(Rect2(40,772+app.layout_extra*0.48,640,336+app.layout_extra*0.52),Color(0.17,0.24,0.19,0.08))
