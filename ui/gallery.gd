extends Control
var app: Control
func configure(owner_app: Control):
	app=owner_app
	var root=self
	app.populate_header(root,app.phrase(["Collections","المجموعات","Coleções","Коллекции","Koleksiyonlar"]),app.show_home)
	var surface=app.light_surface(root,Rect2(20,120,680,1130))
	var intro=app.place_label(surface,app.phrase(["Find your next puzzle","اختر لغزك القادم","Escolha seu puzzle","Выберите пазл","Yapbozunu seç"]),Rect2(24,15,632,60),30,Color("fff4dc"))
	intro.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(20,175)
	scroll.size=Vector2(640,925)
	var filters=HBoxContainer.new()
	filters.position=Vector2(20,80)
	filters.size=Vector2(640,75)
	filters.add_theme_constant_override("separation",8)
	surface.add_child(filters)
	for key in ["all","art","photo"]:
		if app.kids_mode and key=="photo": continue
		if app.play_mode=="classic" and key=="art": continue
		var fb=Button.new()
		fb.text={"all":app.phrase(["All","الكل","Todos","Все","Tümü"]),"art":app.phrase(["Art","رسومات","Arte","Рисунки","Çizim"]),"photo":app.phrase(["Photos","صور","Fotos","Фото","Fotoğraf"])}[key]
		fb.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		app.style_button(fb,Color("23864d") if app.collection_filter==key else Color("24576d"))
		fb.add_theme_font_size_override("font_size",24)
		filters.add_child(fb)
		fb.pressed.connect(func(): app.collection_filter=key; app.show_gallery())
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	surface.add_child(scroll)
	var grid=GridContainer.new()
	grid.columns=2
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",18)
	scroll.add_child(grid)
	for i in range(app.photos.size()):
		var is_art=app.family_photos.has(app.photos[i])
		if app.collection_filter=="art" and not is_art: continue
		if app.collection_filter=="photo" and is_art: continue
		var tile=Panel.new()
		tile.clip_contents=true
		tile.custom_minimum_size=Vector2(300,265)
		var st=StyleBoxFlat.new()
		st.bg_color=Color("233e61")
		st.set_border_width_all(3)
		st.border_color=Color("d9b16b")
		st.set_corner_radius_all(18)
		tile.add_theme_stylebox_override("panel",st)
		grid.add_child(tile)
		var b=TextureButton.new()
		b.texture_normal=load(app.photos[i])
		b.ignore_texture_size=true
		b.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_COVERED
		b.position=Vector2(8,8)
		b.size=Vector2(284,205)
		tile.add_child(b)
		b.pressed.connect(func(): app.image_index=i; app.difficulty())
		var category=app.phrase(["Nature","الطبيعة","Natureza","Природа","Doğa"])
		if is_art:
			var art_names={"balloons":app.phrase(["Balloons","مناطيد","Balões","Шары","Balonlar"]),"garden":app.phrase(["Garden","حديقة","Jardim","Сад","Bahçe"]),"space":app.phrase(["Space","الفضاء","Espaço","Космос","Uzay"]),"train":app.phrase(["Train","قطار","Trem","Поезд","Tren"]),"fruit":app.phrase(["Fruit","فواكه","Frutas","Фрукты","Meyve"]),"village":app.phrase(["Village","قرية","Vila","Деревня","Köy"])}
			category=art_names.get(app.photos[i].get_file().get_basename().replace("_3d","").replace("family_",""),app.phrase(["Art","رسومات","Arte","Рисунки","Çizim"]))
		elif i-(app.family_photos.size() if app.play_mode=="family" else 0)<app.photo_credits.size() and str(app.photo_credits[i-(app.family_photos.size() if app.play_mode=="family" else 0)].get("category",""))=="flowers":
			category=app.phrase(["Flowers","الزهور","Flores","Цветы","Çiçekler"])
		var text=app.place_label(tile,category+"  •  "+str(i+1),Rect2(12,214,276,45),23,Color("fff2d8"))
		text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
