extends Control
var app: Control
func configure(owner_app: Control):
	app=owner_app
	var root=self
	app.populate_header(root,app.w(3),app.show_gallery)
	var surface=app.light_surface(root,Rect2(20,120,680,1130))
	var preview=TextureRect.new()
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.texture=load(app.photos[app.image_index])
	preview.position=Vector2(20,20)
	preview.size=Vector2(640,420)
	preview.clip_contents=true
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	surface.add_child(preview)
	var heading=app.place_label(surface,app.phrase(["Choose your challenge","اختر مستوى التحدي","Escolha seu desafio","Выберите сложность","Zorluk seç"]),Rect2(20,445,640,60),32,Color("fff4dc"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var choices=[Vector2i(3,2),Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(20,10)]
	if app.kids_mode: choices=[Vector2i(2,2),Vector2i(3,2),Vector2i(3,3),Vector2i(4,3)]
	elif app.play_mode=="family": choices=[Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8)]
	else: choices=[Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(20,10)]
	for i in range(choices.size()):
		var dims=choices[i]
		var b=app.place_button(surface,str(dims.x*dims.y)+" "+app.w(7),Rect2(20+(i%2)*325,520+floori(float(i)/2)*205,315,178),func(): app.cols=dims.x; app.rows=dims.y; app.start(false),Color("23864d") if i==1 else Color("24576d"))
		b.add_theme_font_size_override("font_size",32)
	var footer=app.place_label(surface,app.phrase(["Relax at your own pace","العب على راحتك","Jogue no seu ritmo","Играйте в своём темпе","Kendi hızında oyna"]),Rect2(20,975,640,80),26,Color("e6edf8"))
	footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
