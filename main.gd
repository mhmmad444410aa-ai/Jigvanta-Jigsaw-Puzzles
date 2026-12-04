extends Control
const SAVE = "user://puzzle.json"
const WORDS = {
"en":["Play","Continue","Language","Choose difficulty","Hint","Home","Completed!","Pieces"],
"ar":["العب","متابعة","اللغة","اختر الصعوبة","تلميح","الرئيسية","أحسنت!","قطعة"],
"pt":["Jogar","Continuar","Idioma","Escolha a dificuldade","Dica","Início","Concluído!","Peças"],
"ru":["Играть","Продолжить","Язык","Выберите сложность","Подсказка","Главная","Готово!","Детали"],
"tr":["Oyna","Devam et","Dil","Zorluk seç","İpucu","Ana sayfa","Tamamlandı!","Parça"]}
var ui_skin: Theme
var casual_button: Texture2D
var casual_panel: Texture2D
var casual_primary: Texture2D
var wood_texture: Texture2D
var lang = "en"
var screen = "home"
var ui: VBoxContainer
var board: Node2D
var capture_mode = false
var photo_credits: Array = []
var credits_open = false
var collection_filter = "all"
var tex: Texture2D
var cols = 4
var rows = 3
var cell = 120.0
var origin = Vector2(60,230)
var positions: Array = []
var locked: Array = []
var paths: Array = []
var meshes: Array = []
var drag = -1
var tray_page = 0
var tray_size = 6
var tray_ids: Array = []
var tray_label: Label
var preview_on = true
var meter: ProgressBar
var active_touch = -1
var elapsed_label: Label
var elapsed_seconds=0.0
var edge_only=false
var hints_used=0
var sound_enabled=true
var rewards: Dictionary={}
var earned_stars=0
var audio: AudioStreamPlayer
var snap_fx: Node2D
var offset = Vector2.ZERO
var progress: Label
var image_index = 0
var kids_mode = false
var play_mode = "classic"
var victory_shown = false
var family_photos = ["res://art/kids/balloons_deluxe.svg","res://art/kids/garden.svg","res://art/kids/space.svg","res://art/kids/train.svg","res://art/kids/fruit.svg","res://art/kids/village.svg"]
var scenic_photos: Array = []
var photos = ["res://art/landscape.svg","res://art/coast.svg","res://art/garden.svg"]
func _ready():
	install_skin()
	load_rewards()
	load_photo_catalog()
	load_3d_art()
	scenic_photos=photos.duplicate()
	lang = OS.get_locale_language()
	if not WORDS.has(lang): lang = "en"
	show_home()
	if "--capture" in OS.get_cmdline_user_args():
		capture_mode = true
		capture_screens.call_deferred()
func load_3d_art():
	var kinds=["balloons","garden","space","train","fruit","village"]
	for i in range(kinds.size()):
		var path="res://art/photos/family_"+kinds[i]+".jpg"
		if ResourceLoader.exists(path): family_photos[i]=path
	if "--capture" in OS.get_cmdline_user_args():
		for path in family_photos:
			assert(path.begins_with("res://art/photos/family_"),"Missing reviewed artwork: "+path)
func load_photo_catalog():
	var file = FileAccess.open("res://art/photos/credits.json",FileAccess.READ)
	if not file: return
	var data = JSON.parse_string(file.get_as_text())
	if not data is Array: return
	var imported = []
	for entry in data:
		var path = "res://art/photos/" + str(entry.get("id","")) + ".jpg"
		if ResourceLoader.exists(path):
			if not str(entry.get("id","")).begins_with("family_"): imported.append(path)
			photo_credits.append(entry)
	if not imported.is_empty(): photos = imported
	else: push_warning("Photo catalog missing; using development placeholders")
func w(i:int)->String: return WORDS[lang][i]
func clear_screen():
	drag = -1
	active_touch = -1
	for child in get_children():
		remove_child(child)
		child.queue_free()
	queue_redraw()
func panel():
	ui = VBoxContainer.new()
	ui.position = Vector2(45,50)
	ui.size = Vector2(630,1180)
	ui.add_theme_constant_override("separation",18)
	ui.layout_direction = Control.LAYOUT_DIRECTION_RTL if lang == "ar" else Control.LAYOUT_DIRECTION_LTR
	add_child(ui)
func label(s:String, sz:int):
	var l = Label.new()
	l.text = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",sz)
	ui.add_child(l)
	return l
func install_skin():
	ui_skin=Theme.new()
	if ResourceLoader.exists("res://art/casual/button.png"): casual_button=load("res://art/casual/button.png")
	if ResourceLoader.exists("res://art/casual/panel.png"): casual_panel=load("res://art/casual/panel.png")
	if ResourceLoader.exists("res://art/casual/primary.png"): casual_primary=load("res://art/casual/primary.png")
	var font_path="res://art/external_ui/interface.ttf"
	if ResourceLoader.exists(font_path): ui_skin.default_font=load(font_path)
	ui_skin.default_font_size=26
	theme=ui_skin
	var wood_path="res://art/external_ui/wood.jpg"
	wood_texture=load(wood_path) if ResourceLoader.exists(wood_path) else preload("res://art/ui/wood.svg")
func style_button(b:Button, accent:Color):
	var primary=accent.g>accent.b
	var base=Color("bd7825") if primary else Color("203e65")
	var ink=Color("fff7df")
	b.add_theme_font_size_override("font_size",28)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(key,ink)
	b.add_theme_color_override("font_disabled_color",Color("b6bcc9"))
	b.add_theme_color_override("font_outline_color",Color("17233b"))
	b.add_theme_constant_override("outline_size",3)
	for state in ["normal","hover","pressed","focus","disabled"]:
		var st=StyleBoxFlat.new()
		st.bg_color=base.lightened(0.14) if state=="hover" else (base.darkened(0.18) if state=="pressed" else base)
		if state=="disabled": st.bg_color=Color("455268")
		st.set_corner_radius_all(18)
		st.set_border_width_all(3)
		st.border_color=Color("f2ce82") if state!="disabled" else Color("62718a")
		st.border_width_bottom=6
		st.shadow_color=Color(0.02,0.06,0.12,0.48)
		st.shadow_size=6 if state!="pressed" else 0
		st.shadow_offset=Vector2(0,5)
		b.add_theme_stylebox_override(state,st)
		var file="res://art/casual/primary.png" if primary else "res://art/casual/button.png"
		if ResourceLoader.exists(file) and state!="disabled":
			var skin=StyleBoxTexture.new()
			skin.texture=load(file)
			var margin=minf(18.0,minf(skin.texture.get_width(),skin.texture.get_height())/3.0)
			for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
				skin.set_texture_margin(side,margin)
				skin.set_content_margin(side,10)
			skin.modulate_color=Color(0.78,0.78,0.78) if state=="pressed" else (Color(1.12,1.12,1.12) if state=="hover" else Color.WHITE)
			b.add_theme_stylebox_override(state,skin)
func button(s:String, action:Callable):
	var b = Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(0,80)
	style_button(b,Color("24576d"))
	ui.add_child(b)
	b.pressed.connect(action)
	return b
func phrase(values:Array)->String:
	return values[["en","ar","pt","ru","tr"].find(lang)]
func photo_card(parent:Control, index:int, dimensions:Vector2, action:Callable):
	var b = Button.new()
	b.custom_minimum_size = dimensions
	b.clip_contents = true
	style_button(b,Color("244c5f"))
	parent.add_child(b)
	var image = TextureRect.new()
	image.texture = load(photos[index])
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.offset_left = 7
	image.offset_right = -7
	image.offset_top = 7
	image.offset_bottom = -7
	b.pressed.connect(action)
	return b
func place_label(parent:Control, value:String, rect:Rect2, font_size:int, color:Color):
	var l=Label.new()
	l.text=value
	l.position=rect.position
	l.size=rect.size
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l
func place_button(parent:Control,value:String,rect:Rect2,action:Callable,accent:Color):
	var b=Button.new()
	b.text=value
	b.position=rect.position
	b.size=rect.size
	style_button(b,accent)
	parent.add_child(b)
	b.pressed.connect(action)
	return b
func show_home():
	kids_mode=false
	play_mode="classic"
	collection_filter="all"
	photos=scenic_photos.duplicate()
	image_index=clampi(image_index,0,photos.size()-1)
	screen="home"
	clear_screen()
	var root=Control.new()
	root.size=Vector2(720,1280)
	root.clip_contents=true
	add_child(root)
	var hero=TextureRect.new()
	hero.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hero.texture=load(scenic_photos[0])
	hero.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(hero)
	hero.size=Vector2(720,405)
	var shade=ColorRect.new()
	shade.color=Color(0.03,0.07,0.15,0.48)
	shade.size=hero.size
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	var emblem=TextureRect.new()
	emblem.texture=preload("res://art/ui/emblem.svg")
	emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.position=Vector2(305,5)
	emblem.size=Vector2(110,110)
	emblem.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(emblem)
	var brand=place_label(root,"JIGVANTA",Rect2(28,110,664,84),70,Color("ffe2a0"))
	brand.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_outline_color",Color("17233b"))
	brand.add_theme_constant_override("outline_size",8)
	var sub=place_label(root,"J I G S A W   P U Z Z L E S",Rect2(20,198,680,44),24,Color.WHITE)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	place_button(root,"⚙",Rect2(620,18,74,70),show_languages,Color("24576d"))
	place_button(root,phrase(["Daily puzzle","لغز اليوم","Desafio diário","Пазл дня","Günün yapbozu"]),Rect2(135,259,450,90),daily_puzzle,Color("23864d"))
	var h=place_label(root,phrase(["Choose your collection","اختر مجموعتك","Escolha sua coleção","Выберите коллекцию","Koleksiyonunu seç"]),Rect2(28,410,664,56),32,Color("fff1d5"))
	h.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	mode_card(root,Rect2(24,465,216,540),family_photos[0],phrase(["Kids","الأطفال","Crianças","Дети","Çocuklar"]),"4–12 "+w(7),"kids",Color("655197"))
	mode_card(root,Rect2(252,465,216,540),family_photos[1],phrase(["Family","العائلة","Família","Семья","Aile"]),"12–96 "+w(7),"family",Color("9b573d"))
	mode_card(root,Rect2(480,465,216,540),scenic_photos[mini(1,scenic_photos.size()-1)],phrase(["Classic","كلاسيكي","Clássico","Классика","Klasik"]),"24–200 "+w(7),"classic",Color("31567b"))
	var resume=place_button(root,w(1),Rect2(26,1050,326,92),restore,Color("24576d"))
	resume.disabled=not FileAccess.file_exists(SAVE)
	place_button(root,phrase(["Photo credits","حقوق الصور","Créditos","Авторы фото","Fotoğraf kaynakları"]),Rect2(368,1050,326,92),show_credits,Color("24576d")).add_theme_font_size_override("font_size",22)
func mode_card(parent:Control,rect:Rect2,path:String,title:String,subtitle:String,mode:String,accent:Color):
	var card=Panel.new()
	card.position=rect.position
	card.size=rect.size
	card.clip_contents=true
	var st=StyleBoxFlat.new()
	st.bg_color=accent
	st.set_corner_radius_all(24)
	st.set_border_width_all(3)
	st.border_color=Color("efc97c")
	st.shadow_color=Color(0,0,0,0.35)
	st.shadow_size=8
	card.add_theme_stylebox_override("panel",st)
	parent.add_child(card)
	var pic=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture=load(path)
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(pic)
	pic.position=Vector2(8,8)
	pic.size=Vector2(rect.size.x-16,rect.size.y-160)
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var title_label=place_label(card,title,Rect2(8,rect.size.y-145,rect.size.x-16,58),29,Color("fff5df"))
	title_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var details=place_label(card,subtitle,Rect2(8,rect.size.y-91,rect.size.x-16,40),21,Color("f5dfbc"))
	details.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var hit=Button.new()
	hit.flat=true
	hit.position=Vector2.ZERO
	hit.size=rect.size
	card.add_child(hit)
	hit.pressed.connect(func(): open_mode(mode))
func open_mode(mode:String):
	collection_filter="all"
	play_mode=mode
	kids_mode=mode=="kids"
	photos=family_photos.duplicate() if kids_mode else (family_photos+scenic_photos if mode=="family" else scenic_photos.duplicate())
	image_index=0
	show_gallery()
func open_family():
	open_mode("kids")
func daily_puzzle():
	play_mode="classic"
	kids_mode=false
	photos=scenic_photos.duplicate()
	var date = Time.get_date_dict_from_system()
	image_index = (int(date.year)*372+int(date.month)*31+int(date.day))%photos.size()
	cols=6
	rows=4
	start(false)
func show_languages():
	screen = "languages"
	clear_screen(); panel()
	label(w(2),48)
	button(phrase(["Sound effects","المؤثرات الصوتية","Efeitos sonoros","Звуковые эффекты","Ses efektleri"])+": "+("✓" if sound_enabled else "×"),func(): sound_enabled=not sound_enabled; persist_rewards(); show_languages())
	for code in WORDS:
		button({"en":"English","ar":"العربية","pt":"Português","ru":"Русский","tr":"Türkçe"}[code],func(): lang=code; show_home())
func light_surface(parent:Control,rect:Rect2):
	var p=Panel.new()
	p.position=rect.position
	p.size=rect.size
	var st=StyleBoxFlat.new()
	st.bg_color=Color("faf6eb")
	st.set_corner_radius_all(30)
	st.shadow_color=Color(0,0,0,0.24)
	st.shadow_size=12
	p.add_theme_stylebox_override("panel",st)
	if casual_panel != null:
		var skin=StyleBoxTexture.new()
		skin.texture=casual_panel
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: skin.set_texture_margin(side,minf(22.0,minf(casual_panel.get_width(),casual_panel.get_height())/3.0))
		p.add_theme_stylebox_override("panel",skin)
	parent.add_child(p)
	return p
func gallery_root(title:String,back:Callable):
	var root=Control.new()
	root.size=Vector2(720,1280)
	add_child(root)
	place_button(root,"‹",Rect2(24,24,76,76),back,Color("24576d"))
	var heading=place_label(root,title,Rect2(112,22,580,80),39,Color("f8f2df"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return root
func show_gallery():
	screen="gallery"
	clear_screen()
	var root=gallery_root(phrase(["Collections","المجموعات","Coleções","Коллекции","Koleksiyonlar"]),show_home)
	var surface=light_surface(root,Rect2(20,120,680,1130))
	var intro=place_label(surface,phrase(["Find your next puzzle","اختر لغزك القادم","Escolha seu puzzle","Выберите пазл","Yapbozunu seç"]),Rect2(24,15,632,60),30,Color("fff4dc"))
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
		if kids_mode and key=="photo": continue
		if play_mode=="classic" and key=="art": continue
		var fb=Button.new()
		fb.text={"all":phrase(["All","الكل","Todos","Все","Tümü"]),"art":phrase(["Art","رسومات","Arte","Рисунки","Çizim"]),"photo":phrase(["Photos","صور","Fotos","Фото","Fotoğraf"])}[key]
		fb.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		style_button(fb,Color("23864d") if collection_filter==key else Color("24576d"))
		fb.add_theme_font_size_override("font_size",24)
		filters.add_child(fb)
		fb.pressed.connect(func(): collection_filter=key; show_gallery())
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	surface.add_child(scroll)
	var grid=GridContainer.new()
	grid.columns=2
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",18)
	scroll.add_child(grid)
	for i in range(photos.size()):
		var is_art=family_photos.has(photos[i])
		if collection_filter=="art" and not is_art: continue
		if collection_filter=="photo" and is_art: continue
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
		b.texture_normal=load(photos[i])
		b.ignore_texture_size=true
		b.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_COVERED
		b.position=Vector2(8,8)
		b.size=Vector2(284,205)
		tile.add_child(b)
		b.pressed.connect(func(): image_index=i; difficulty())
		var category=phrase(["Nature","الطبيعة","Natureza","Природа","Doğa"])
		if is_art:
			var art_names={"balloons":phrase(["Balloons","مناطيد","Balões","Шары","Balonlar"]),"garden":phrase(["Garden","حديقة","Jardim","Сад","Bahçe"]),"space":phrase(["Space","الفضاء","Espaço","Космос","Uzay"]),"train":phrase(["Train","قطار","Trem","Поезд","Tren"]),"fruit":phrase(["Fruit","فواكه","Frutas","Фрукты","Meyve"]),"village":phrase(["Village","قرية","Vila","Деревня","Köy"])}
			category=art_names.get(photos[i].get_file().get_basename().replace("_3d","").replace("family_",""),phrase(["Art","رسومات","Arte","Рисунки","Çizim"]))
		elif i-(family_photos.size() if play_mode=="family" else 0)<photo_credits.size() and str(photo_credits[i-(family_photos.size() if play_mode=="family" else 0)].get("category",""))=="flowers":
			category=phrase(["Flowers","الزهور","Flores","Цветы","Çiçekler"])
		var text=place_label(tile,category+"  •  "+str(i+1),Rect2(12,214,276,45),23,Color("fff2d8"))
		text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func difficulty():
	screen="difficulty"
	clear_screen()
	var root=gallery_root(w(3),show_gallery)
	var surface=light_surface(root,Rect2(20,120,680,1130))
	var preview=TextureRect.new()
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.texture=load(photos[image_index])
	preview.position=Vector2(20,20)
	preview.size=Vector2(640,440)
	preview.clip_contents=true
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	surface.add_child(preview)
	var heading=place_label(surface,phrase(["Choose your challenge","اختر مستوى التحدي","Escolha seu desafio","Выберите сложность","Zorluk seç"]),Rect2(20,465,640,60),32,Color("193b46"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var choices=[Vector2i(3,2),Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(20,10)]
	if kids_mode: choices=[Vector2i(2,2),Vector2i(3,2),Vector2i(3,3),Vector2i(4,3)]
	elif play_mode=="family": choices=[Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8)]
	else: choices=[Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(20,10)]
	for i in range(choices.size()):
		var dims=choices[i]
		var b=place_button(surface,str(dims.x*dims.y)+" "+w(7),Rect2(20+(i%2)*325,545+floori(float(i)/2)*190,315,165),func(): cols=dims.x; rows=dims.y; start(false),Color("23864d") if i==1 else Color("24576d"))
		b.add_theme_font_size_override("font_size",32)
	var footer=place_label(surface,phrase(["Relax at your own pace","العب على راحتك","Jogue no seu ritmo","Играйте в своём темпе","Kendi hızında oyna"]),Rect2(20,975,640,80),26,Color("e6edf8"))
	footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func start(restoring:bool):
	screen="game"; clear_screen()
	victory_shown=false
	elapsed_seconds=0.0
	hints_used=0
	edge_only=false
	tray_page=0
	preview_on=true
	tray_ids.clear()
	tex=load(photos[image_index]); cell=minf(600.0/cols,420.0/rows)
	origin=Vector2((720-cols*cell)/2.0,220+(420-rows*cell)/2.0)
	paths.clear(); meshes.clear()
	if not restoring:
		positions.clear()
		locked.clear()
	for y in range(rows):
		for x in range(cols):
			var poly = piece_polygon(x,y)
			paths.append(poly)
			var uv=PackedVector2Array()
			for p in poly: uv.append((p+Vector2(x,y)*cell)/Vector2(cols*cell,rows*cell)*tex.get_size())
			var node=Polygon2D.new(); node.polygon=poly; node.uv=uv; node.texture=tex
			node.antialiased=true
			var shadow=Polygon2D.new()
			shadow.polygon=poly
			shadow.color=Color(0.09,0.045,0.02,0.55)
			shadow.position=Vector2(3,6)
			shadow.show_behind_parent=true
			shadow.name="PieceShadow"
			node.add_child(shadow)
			add_child(node); meshes.append(node)
			if not restoring:
				positions.append(Vector2.ZERO)
				locked.append(false)
			node.position=Vector2(positions[y*cols+x][0],positions[y*cols+x][1]) if restoring else positions[y*cols+x]
			positions[y*cols+x]=node.position
			var line=Line2D.new(); line.points=poly; line.closed=true; line.width=1.25; line.antialiased=true; line.default_color=Color(0.12,0.09,0.07,0.78); node.add_child(line)
			var bevel=Line2D.new(); bevel.points=poly; bevel.closed=true; bevel.width=1.0; bevel.antialiased=true; bevel.position=Vector2(0,-0.7); bevel.default_color=Color(1,0.92,0.75,0.48); node.add_child(bevel)
			if not locked[y*cols+x]: tray_ids.append(y*cols+x)
			else:
				node.position=target(y*cols+x)
				shadow.hide()
	if not restoring: tray_ids.shuffle()
	panel(); ui.position=Vector2(40,18); ui.size=Vector2(640,180)
	ui.add_theme_constant_override("separation",8)
	var header=HBoxContainer.new()
	ui.add_child(header)
	progress=Label.new()
	progress.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	progress.add_theme_font_size_override("font_size",30)
	header.add_child(progress)
	elapsed_label=Label.new()
	elapsed_label.add_theme_font_size_override("font_size",28)
	header.add_child(elapsed_label)
	elapsed_label.text="00:00"
	meter=ProgressBar.new()
	meter.max_value=cols*rows
	meter.show_percentage=false
	meter.custom_minimum_size=Vector2(0,18)
	var fill=StyleBoxFlat.new()
	fill.bg_color=Color("e7b758")
	fill.set_corner_radius_all(9)
	meter.add_theme_stylebox_override("fill",fill)
	var track=StyleBoxFlat.new()
	track.bg_color=Color("29485c")
	track.set_corner_radius_all(9)
	meter.add_theme_stylebox_override("background",track)
	ui.add_child(meter)
	var bar=HBoxContainer.new(); ui.add_child(bar)
	for entry in [[w(5),show_home],[w(4),hint]]:
		var b=Button.new(); b.text=entry[0]; b.custom_minimum_size=Vector2(310,65); style_button(b,Color("24576d")); bar.add_child(b); b.pressed.connect(entry[1])
	setup_tray_controls()
	layout_tray()
	refresh(); save_game(); queue_redraw()
func piece_polygon(x:int,y:int)->PackedVector2Array:
	var a=PackedVector2Array()
	var corners=[Vector2.ZERO,Vector2(cell,0),Vector2(cell,cell),Vector2(0,cell)]
	var signs=[0 if y==0 else -edge_sign(x,y-1,1),0 if x==cols-1 else edge_sign(x,y,0),0 if y==rows-1 else edge_sign(x,y,1),0 if x==0 else -edge_sign(x-1,y,0)]
	for side in range(4):
		var p:Vector2=corners[side]; var q:Vector2=corners[(side+1)%4]; var d=q-p; var normal=Vector2(d.y,-d.x).normalized()
		for j in range(40):
			var t=j/40.0
			var shift=0.0
			var bump=0.0
			if signs[side]!=0 and t>=0.3 and t<=0.7:
				var u=(t-0.3)/0.4
				bump=sin(PI*u)*cell*0.22*signs[side]
				shift=-sin(TAU*u)*0.075
			a.append(p+d*(t+shift)+normal*bump)
	return a
func edge_sign(x:int,y:int,axis:int)->int: return 1 if (x*7+y*11+axis)%2==0 else -1
func target(i:int)->Vector2: return origin+Vector2(i%cols,floori(float(i)/cols))*cell
func draw_frame(rect:Rect2):
	var st=StyleBoxFlat.new()
	st.bg_color=Color("a76937")
	st.set_corner_radius_all(20)
	st.set_border_width_all(5)
	st.border_color=Color("eac187")
	st.shadow_color=Color(0,0,0,0.55)
	st.shadow_size=12
	st.shadow_offset=Vector2(0,8)
	draw_style_box(st,rect)
	var inner=StyleBoxFlat.new()
	inner.bg_color=Color("744528")
	inner.set_corner_radius_all(11)
	inner.set_border_width_all(2)
	inner.border_color=Color("f2d3a1")
	draw_style_box(inner,rect.grow(-9))
func _draw():
	for y in range(0,1280,8):
		draw_rect(Rect2(0,y,720,8),Color("385581").lerp(Color("211d42"),float(y)/1280.0))
	if screen=="game":
		draw_frame(Rect2(origin-Vector2(19,19),Vector2(cols,rows)*cell+Vector2(38,38)))
		draw_texture_rect(wood_texture,Rect2(origin,Vector2(cols,rows)*cell),false)
		if preview_on: draw_texture_rect(tex,Rect2(origin,Vector2(cols,rows)*cell),false,Color(1,1,1,0.16))
		draw_frame(Rect2(24,756,672,368))
		draw_texture_rect(wood_texture,Rect2(38,770,644,340),false,Color(0.8,0.75,0.68))
		for i in range(paths.size()):
			var p=PackedVector2Array()
			for v in paths[i]: p.append(v+target(i))
			p.append(p[0]); draw_polyline(p,Color("71563e"),1.0,true)
func _input(e):
	if screen!="game": return
	var press=false; var release=false; var motion=false; var pos=Vector2.ZERO
	if e is InputEventScreenTouch:
		if e.pressed:
			if active_touch!=-1: return
			active_touch=e.index
		elif active_touch!=e.index: return
		else: active_touch=-1
		press=e.pressed; release=not e.pressed; pos=e.position
	elif e is InputEventScreenDrag:
		if e.index!=active_touch: return
		motion=true; pos=e.position
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT: press=e.pressed; release=not e.pressed; pos=e.position
	elif e is InputEventMouseMotion: motion=true; pos=e.position
	else: return
	if press and pos.y>200 and pos.y<1120:
		var children=get_children(); children.reverse()
		for node in children:
			var i=meshes.find(node)
			if i>=0 and node.visible and not locked[i] and Geometry2D.is_point_in_polygon(pos-node.position,paths[i]):
				drag=i; offset=pos-node.position; node.z_index=10; node.get_node("PieceShadow").position=Vector2(7,10); break
	if motion and drag>=0: meshes[drag].position=pos-offset
	if release and drag>=0:
		var i=drag; drag=-1
		meshes[i].z_index=0
		meshes[i].get_node("PieceShadow").position=Vector2(3,6)
		if meshes[i].position.distance_to(target(i))<cell*0.35: lock_piece(i)
		else: layout_tray()
		positions[i]=meshes[i].position; save_game(); refresh()
func lock_piece(i:int):
	locked[i]=true; meshes[i].position=target(i); positions[i]=target(i); meshes[i].visible=true; move_child(meshes[i],0)
	var shadow=meshes[i].get_node_or_null("PieceShadow")
	if shadow: shadow.hide()
	if not capture_mode:
		play_effect("snap")
		var piece=meshes[i]
		piece.modulate=Color(1.35,1.35,1.35)
		create_tween().tween_property(piece,"modulate",Color.WHITE,0.22)
	tray_ids.erase(i)
	layout_tray()
func hint():
	var i=locked.find(false)
	if i>=0:
		hints_used+=1
		lock_piece(i)
		save_game()
		refresh()
func refresh():
	meter.value=locked.count(true)
	progress.text=w(6) if locked.count(true)==locked.size() else str(locked.count(true))+" / "+str(locked.size())+" "+w(7)
	if locked.count(true)==locked.size() and not victory_shown and not capture_mode:
		victory_shown=true
		register_completion()
		show_victory.call_deferred()
func save_game():
	if capture_mode: return
	var p=[]
	for v in positions: p.append([v.x,v.y])
	var f=FileAccess.open(SAVE,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"cols":cols,"rows":rows,"image":image_index,"positions":p,"locked":locked,"kids":kids_mode,"mode":play_mode,"elapsed":elapsed_seconds,"hints":hints_used}))
func restore():
	var f=FileAccess.open(SAVE,FileAccess.READ)
	if not f: return
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary: return
	kids_mode=bool(d.get("kids",false))
	play_mode=str(d.get("mode","kids" if kids_mode else "classic"))
	photos=family_photos.duplicate() if kids_mode else (family_photos+scenic_photos if play_mode=="family" else scenic_photos.duplicate())
	cols=int(d.get("cols",4)); rows=int(d.get("rows",3)); image_index=int(d.get("image",0)); positions=d.get("positions",[]); locked=d.get("locked",[])
	if positions.size()!=cols*rows or locked.size()!=cols*rows or image_index<0 or image_index>=photos.size(): return
	start(true)
	elapsed_seconds=float(d.get("elapsed",0.0))
	hints_used=int(d.get("hints",0))

func capture_frame(name:String):
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		get_tree().quit(2)
		return
	var result = image.save_png("res://screenshots/" + name + ".png")
	if result != OK:
		get_tree().quit(3)

func capture_screens():
	if casual_button == null or casual_panel == null or casual_primary == null:
		push_error("Required casual UI textures missing")
		get_tree().quit(12)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
	lang = "en"
	seed(12345)
	show_home()
	await capture_frame("01-home")
	show_gallery()
	await capture_frame("02-gallery")
	difficulty()
	await capture_frame("03-difficulty")
	cols = 6
	rows = 4
	start(false)
	if meshes.size() != 24:
		get_tree().quit(4)
		return
	for poly in paths:
		if Geometry2D.triangulate_polygon(poly).is_empty():
			push_error("Invalid puzzle polygon")
			get_tree().quit(7)
			return
		for point in poly:
			if point.x < -cell*0.25 or point.x > cell*1.25 or point.y < -cell*0.25 or point.y > cell*1.25:
				push_error("Piece geometry exceeds bounds")
				get_tree().quit(8)
				return
	for i in range(8):
		hint()
	if locked.count(true) != 8:
		get_tree().quit(5)
		return
	await capture_frame("04-gameplay")
	for i in range(16):
		hint()
	if locked.count(true) != 24:
		get_tree().quit(6)
		return
	await capture_frame("05-completed")
	var rendered=get_viewport().get_texture().get_image()
	var original=tex.get_image()
	var good=0
	for y in range(4):
		for x in range(6):
			var uv=Vector2((x+0.5)/6.0,(y+0.5)/4.0)
			var a=rendered.get_pixelv(Vector2i(origin+uv*Vector2(cols,rows)*cell))
			var b=original.get_pixelv(Vector2i(uv*Vector2(original.get_size())))
			if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)<0.25: good+=1
	if good<22:
		push_error("Completed puzzle visual comparison failed: "+str(good))
		get_tree().quit(9)
		return
	show_victory()
	await capture_frame("09-victory")
	open_family()
	await capture_frame("06-family-gallery")
	difficulty()
	await capture_frame("07-family-difficulty")
	cols=3
	rows=2
	start(false)
	if meshes.size()!=6:
		get_tree().quit(10)
		return
	await capture_frame("08-family-gameplay")
	for code in ["ar","pt","ru","tr"]:
		lang=code
		show_home()
		await capture_frame("10-home-"+code)
		open_mode("kids")
		difficulty()
		await capture_frame("11-difficulty-"+code)
	get_tree().quit()

func show_credits():
	screen = "credits"
	clear_screen()
	panel()
	label({"en":"Photo credits","ar":"حقوق الصور","pt":"Créditos","ru":"Авторы фото","tr":"Fotoğraf kaynakları"}[lang],38)
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(630,900)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	var list = VBoxContainer.new()
	list.custom_minimum_size.x = 600
	scroll.add_child(list)
	for entry in photo_credits:
		var item = Label.new()
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item.text = str(entry.get("file","")) + "\n" + str(entry.get("author","")) + "\n" + str(entry.get("license","")) + "\n" + str(entry.get("license_url","")) + "\n" + str(entry.get("source","")) + "\n"
		item.add_theme_font_size_override("font_size",20)
		list.add_child(item)
	button(w(5),show_home)

func setup_tray_controls():
	var controls=HBoxContainer.new()
	controls.position=Vector2(40,1135)
	controls.size=Vector2(640,90)
	controls.add_theme_constant_override("separation",12)
	add_child(controls)
	for item in [["‹",func(): tray_page=maxi(0,tray_page-1); layout_tray()],[phrase(["Preview","معاينة","Prévia","Образец","Önizleme"]),func(): preview_on=not preview_on; queue_redraw()],["›",func(): tray_page+=1; layout_tray()]]:
		var b=Button.new()
		b.text=item[0]
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.custom_minimum_size=Vector2(100,80)
		style_button(b,Color("24576d"))
		controls.add_child(b)
		b.pressed.connect(item[1])
	tray_label=Label.new()
	tray_label.position=Vector2(40,710)
	tray_label.size=Vector2(640,48)
	tray_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tray_label.add_theme_font_size_override("font_size",24)
	add_child(tray_label)
	var filter_bar=HBoxContainer.new()
	filter_bar.position=Vector2(40,665)
	filter_bar.size=Vector2(640,44)
	add_child(filter_bar)
	for entry in [[phrase(["Edges","الحواف","Bordas","Края","Kenarlar"]),func(): edge_only=not edge_only; tray_page=0; layout_tray()],[phrase(["Shuffle","خلط","Misturar","Перемешать","Karıştır"]),func(): tray_ids.shuffle(); layout_tray()]]:
		var b=Button.new()
		b.text=entry[0]
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		style_button(b,Color("24576d"))
		b.add_theme_font_size_override("font_size",21)
		filter_bar.add_child(b)
		b.pressed.connect(entry[1])
func layout_tray():
	var displayed=tray_ids.filter(func(id): return not edge_only or is_edge(id))
	if displayed.is_empty() and edge_only:
		edge_only=false
		displayed=tray_ids.duplicate()
	for id in tray_ids: meshes[id].hide()
	var across=maxi(1,floori(620.0/(cell*1.48)))
	var down=maxi(1,floori(310.0/(cell*1.48)))
	tray_size=across*down
	var pages=maxi(1,ceili(float(displayed.size())/tray_size))
	tray_page=clampi(tray_page,0,pages-1)
	for i in range(displayed.size()):
		var id=displayed[i]
		var visible_now=i>=tray_page*tray_size and i<(tray_page+1)*tray_size
		meshes[id].visible=visible_now
		if visible_now:
			var slot=i-tray_page*tray_size
			meshes[id].position=Vector2(55+(slot%across)*cell*1.48,790+floori(float(slot)/across)*cell*1.48)
			positions[id]=meshes[id].position
	if is_instance_valid(tray_label): tray_label.text=str(tray_page+1)+" / "+str(pages)+"  •  "+str(displayed.size())+" "+w(7)

func show_victory():
	screen="victory"
	clear_screen()
	var root=Control.new()
	root.size=Vector2(720,1280)
	add_child(root)
	var heading=place_label(root,w(6),Rect2(24,55,672,95),58,Color("ffe1a0"))
	if not capture_mode:
		root.modulate.a=0.0
		create_tween().tween_property(root,"modulate:a",1.0,0.26)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	play_effect("win")
	var stars=3 if hints_used==0 else (2 if hints_used<=maxi(1,cols*rows/4) else 1)
	var star=place_label(root,"★ ".repeat(stars)+"☆ ".repeat(3-stars),Rect2(24,155,672,100),68,Color("ffd15e"))
	star.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var surface=light_surface(root,Rect2(24,280,672,590))
	var pic=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture=tex
	pic.position=Vector2(16,16)
	pic.size=Vector2(640,460)
	surface.add_child(pic)
	var info=place_label(surface,str(cols*rows)+" "+w(7)+"   •   "+str(int(elapsed_seconds))+" s",Rect2(16,490,640,75),36,Color("193b46"))
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	place_button(root,phrase(["Next puzzle","اللغز التالي","Próximo puzzle","Следующий пазл","Sonraki yapboz"]),Rect2(24,900,672,100),func(): image_index=(image_index+1)%photos.size(); difficulty(),Color("23864d"))
	place_button(root,phrase(["Replay","إعادة اللعب","Jogar novamente","Повторить","Tekrar oyna"]),Rect2(24,1020,326,90),func(): start(false),Color("24576d"))
	place_button(root,w(5),Rect2(370,1020,326,90),show_home,Color("24576d"))

func is_edge(id:int)->bool:
	var x=id%cols
	var y=floori(float(id)/cols)
	return x==0 or y==0 or x==cols-1 or y==rows-1
func _process(delta:float):
	if screen=="game" and not victory_shown and is_instance_valid(elapsed_label):
		elapsed_seconds+=delta
		var seconds=int(elapsed_seconds)
		elapsed_label.text="%02d:%02d" % [seconds/60,seconds%60]

func play_effect(kind:String):
	if not sound_enabled or capture_mode: return
	var path="res://art/audio/"+kind+".ogg"
	if not ResourceLoader.exists(path): path="res://art/audio/"+kind+".wav"
	if not ResourceLoader.exists(path): return
	if not is_instance_valid(audio):
		audio=AudioStreamPlayer.new()
		add_child(audio)
	audio.stream=load(path)
	audio.volume_db=-16
	audio.play()
func load_rewards():
	var file=FileAccess.open("user://rewards.json",FileAccess.READ)
	if not file: return
	var data=JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		rewards=data.get("records",{})
		sound_enabled=bool(data.get("sound",true))
		for record in rewards.values():
			earned_stars+=int(record.get("stars",0))
func persist_rewards():
	if capture_mode: return
	var file=FileAccess.open("user://rewards.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"records":rewards,"sound":sound_enabled}))
func register_completion():
	var key=photos[image_index]+":"+str(cols)+"x"+str(rows)
	var stars=3 if hints_used==0 else (2 if hints_used<=maxi(1,cols*rows/4) else 1)
	var old=rewards.get(key,{})
	var previous=int(old.get("stars",0))
	earned_stars+=maxi(0,stars-previous)
	rewards[key]={"stars":maxi(stars,previous),"best_seconds":minf(float(old.get("best_seconds",elapsed_seconds)),elapsed_seconds)}
	persist_rewards()
