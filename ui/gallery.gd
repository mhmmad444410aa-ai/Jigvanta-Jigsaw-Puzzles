extends Control
var app: Control
const INK=Color("243b35")
const IVORY=Color("fffcf2")
const GOLD=Color("d8aa66")

func configure(owner_app: Control):
	app=owner_app
	var bg=ColorRect.new()
	bg.color=Color("eee5d3")
	bg.size=Vector2(720,app.screen_height)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var header=Panel.new()
	header.size=Vector2(720,116)
	header.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header.add_theme_stylebox_override("panel",surface(INK,0))
	add_child(header)
	app.populate_header(self,app.phrase(["Collections","المجموعات","Coleções","Коллекции","Koleksiyonlar"]),app.show_home)
	var intro=app.place_label(self,app.phrase(["Find your next puzzle","اختر لغزك القادم","Escolha seu puzzle","Выберите пазл","Yapbozunu seç"]),Rect2(24,124,672,62),32,INK)
	intro.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var filters=HBoxContainer.new()
	filters.position=Vector2(24,192)
	filters.size=Vector2(672,76)
	filters.add_theme_constant_override("separation",12)
	add_child(filters)
	for key in ["all","art","photo"]:
		if app.kids_mode and key=="photo": continue
		if app.play_mode=="classic" and key=="art": continue
		var b=Button.new()
		b.text={"all":app.phrase(["All","الكل","Todos","Все","Tümü"]),"art":app.phrase(["Family","العائلة","Família","Семья","Aile"]),"photo":app.phrase(["Scenery","المناظر","Paisagens","Пейзажи","Manzaralar"])}[key]
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		app.style_button(b,Color("23864d") if app.collection_filter==key else Color("24576d"))
		b.add_theme_font_size_override("font_size",27)
		filters.add_child(b)
		b.pressed.connect(func(): app.collection_filter=key; app.show_gallery())
	var scroll=preload("res://ui/touch_scroll.gd").new()
	scroll.name="GalleryScroll"
	scroll.position=Vector2(22,286)
	scroll.size=Vector2(676,app.screen_height-310)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var stack=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation",18)
	scroll.add_child(stack)
	for i in range(app.photos.size()):
		var path:String=app.photos[i]
		var family:bool=app.family_photos.has(path)
		if app.collection_filter=="art" and not family: continue
		if app.collection_filter=="photo" and family: continue
		var tile=Panel.new()
		tile.clip_contents=true
		tile.mouse_filter=Control.MOUSE_FILTER_PASS
		tile.custom_minimum_size=Vector2(638,389)
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override("panel",surface(IVORY,22))
		stack.add_child(tile)
		var b=TextureButton.new()
		var thumb:String="res://art/thumbs/"+path.get_file()
		b.texture_normal=load(thumb) if ResourceLoader.exists(thumb) else load(path)
		b.ignore_texture_size=true
		b.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_COVERED
		b.position=Vector2(10,10)
		b.size=Vector2(618,286)
		b.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		b.mouse_filter=Control.MOUSE_FILTER_PASS
		tile.add_child(b)
		b.pressed.connect(func(): app.image_index=i; app.difficulty())
		var category:String=category_for(path)
		app.place_label(tile,category,Rect2(22,300,470,47),34,INK)
		var details:String=app.phrase(["Puzzle","لغز","Puzzle","Пазл","Yapboz"])+"  "+str(i+1)
		app.place_label(tile,details,Rect2(22,346,470,34),22,Color("76603f"))
		var choose=app.place_button(tile,app.w(0),Rect2(502,311,122,64),func(): app.image_index=i; app.difficulty(),Color("23864d"))
		choose.add_theme_font_size_override("font_size",24)
		choose.mouse_filter=Control.MOUSE_FILTER_PASS

func category_for(path:String)->String:
	var id:String=path.get_file().get_basename()
	var key:String=id.replace("family_","")
	for entry in app.photo_credits:
		if str(entry.get("id",""))==id:
			key=str(entry.get("category","nature"))
			break
	var names={
		"nature":["Nature","الطبيعة","Natureza","Природа","Doğa"],
		"flowers":["Flowers","الزهور","Flores","Цветы","Çiçekler"],
		"balloons":["Balloons","مناطيد","Balões","Шары","Balonlar"],
		"garden":["Garden","حدائق","Jardim","Сад","Bahçe"],
		"space":["Space","الفضاء","Espaço","Космос","Uzay"],
		"train":["Train","قطار","Trem","Поезд","Tren"],
		"fruit":["Fruit","فواكه","Frutas","Фрукты","Meyve"],
		"village":["Village","قرية","Vila","Деревня","Köy"]
	}
	return app.phrase(names.get(key,names["nature"]))

func surface(color:Color,radius:int)->StyleBoxFlat:
	var st=StyleBoxFlat.new()
	st.bg_color=color
	st.set_corner_radius_all(radius)
	if radius>0:
		st.set_border_width_all(3)
		st.border_color=GOLD
		st.shadow_size=5
		st.shadow_color=Color(0.2,0.15,0.08,0.18)
	return st
