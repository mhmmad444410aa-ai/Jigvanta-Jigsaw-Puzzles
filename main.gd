extends Control
const SAVE = "user://puzzle.json"
const WORDS = {
"en":["Play","Continue","Language","Choose difficulty","Hint","Home","Completed!","Pieces"],
"ar":["العب","متابعة","اللغة","اختر الصعوبة","تلميح","الرئيسية","أحسنت!","قطعة"],
"pt":["Jogar","Continuar","Idioma","Escolha a dificuldade","Dica","Início","Concluído!","Peças"],
"ru":["Играть","Продолжить","Язык","Выберите сложность","Подсказка","Главная","Готово!","Детали"],
"tr":["Oyna","Devam et","Dil","Zorluk seç","İpucu","Ana sayfa","Tamamlandı!","Parça"]}
var lang = "en"
var screen = "home"
var ui: VBoxContainer
var board: Node2D
var capture_mode = false
var photo_credits: Array = []
var credits_open = false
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
var offset = Vector2.ZERO
var progress: Label
var image_index = 0
var kids_mode = false
var family_photos = ["res://art/kids/balloons.svg","res://art/kids/garden.svg","res://art/kids/space.svg"]
var scenic_photos: Array = []
var photos = ["res://art/landscape.svg","res://art/coast.svg","res://art/garden.svg"]
func _ready():
	load_photo_catalog()
	scenic_photos=photos.duplicate()
	lang = OS.get_locale_language()
	if not WORDS.has(lang): lang = "en"
	show_home()
	if "--capture" in OS.get_cmdline_user_args():
		capture_mode = true
		capture_screens.call_deferred()
func load_photo_catalog():
	var file = FileAccess.open("res://art/photos/credits.json",FileAccess.READ)
	if not file: return
	var data = JSON.parse_string(file.get_as_text())
	if not data is Array: return
	var imported = []
	for entry in data:
		var path = "res://art/photos/" + str(entry.get("id","")) + ".jpg"
		if ResourceLoader.exists(path):
			imported.append(path)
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
func style_button(b:Button, accent:Color):
	b.add_theme_font_size_override("font_size",30)
	b.add_theme_color_override("font_color",Color.WHITE)
	b.add_theme_color_override("font_outline_color",Color("112436"))
	b.add_theme_constant_override("outline_size",4)
	var asset = "emerald" if accent.g > accent.b else "navy"
	for state in ["normal","hover","pressed","focus"]:
		var st = StyleBoxTexture.new()
		st.texture = load("res://art/ui/"+asset+".svg")
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
			st.set_texture_margin(side,30)
		st.modulate_color = Color(0.85,0.85,0.85) if state=="pressed" else Color.WHITE
		b.add_theme_stylebox_override(state,st)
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
	photos=scenic_photos.duplicate()
	image_index=clampi(image_index,0,photos.size()-1)
	screen="home"
	clear_screen()
	var root=Control.new()
	root.size=Vector2(720,1280)
	add_child(root)
	var hero=TextureRect.new()
	hero.texture=load(photos[1 if photos.size()>1 else 0])
	hero.position=Vector2(0,0)
	hero.size=Vector2(720,650)
	hero.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(hero)
	var shade=ColorRect.new()
	shade.color=Color(0.025,0.07,0.10,0.27)
	shade.size=hero.size
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	var brand=TextureRect.new()
	brand.texture=preload("res://art/ui/brand.svg")
	brand.position=Vector2(290,28)
	brand.size=Vector2(140,100)
	brand.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	brand.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(brand)
	var brand_name=place_label(root,"JIGVANTA",Rect2(30,125,660,110),76,Color("ffe3a3"))
	brand_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	brand_name.add_theme_color_override("font_outline_color",Color("112436"))
	brand_name.add_theme_constant_override("outline_size",12)
	var brand_sub=place_label(root,"JIGSAW PUZZLES",Rect2(30,230,660,55),32,Color.WHITE)
	brand_sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var gear=place_button(root,"",Rect2(628,24,66,66),show_languages,Color("24576d"))
	gear.text="⚙"
	gear.add_theme_font_size_override("font_size",38)
	var surface=Panel.new()
	surface.position=Vector2(24,490)
	surface.size=Vector2(672,690)
	var st=StyleBoxFlat.new()
	st.bg_color=Color("f5efe2")
	st.set_corner_radius_all(34)
	st.shadow_color=Color(0,0,0,0.25)
	st.shadow_size=18
	surface.add_theme_stylebox_override("panel",st)
	root.add_child(surface)
	var title=place_label(surface,phrase(["Your next escape","رحلتك القادمة","Seu próximo desafio","Ваш новый пазл","Yeni yapbozunuz"]),Rect2(26,20,620,64),42,Color("193b46"))
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	place_button(surface,phrase(["Start a puzzle","ابدأ لغزًا","Jogar agora","Начать пазл","Yapboza başla"]),Rect2(28,100,616,98),show_gallery,Color("23864d"))
	var subtitle=place_label(surface,phrase(["Explore collections","استكشف المجموعات","Explore coleções","Коллекции","Koleksiyonlar"]),Rect2(28,218,616,55),29,Color("193b46"))
	if lang=="ar": subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	for i in range(mini(3,photos.size())):
		var card=TextureButton.new()
		card.texture_normal=load(photos[i])
		card.ignore_texture_size=true
		card.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_COVERED
		card.position=Vector2(28+i*208,280)
		card.size=Vector2(200,150)
		surface.add_child(card)
		card.pressed.connect(func(): image_index=i; difficulty())
	place_button(surface,phrase(["Kids & family","الأطفال والعائلة","Crianças e família","Дети и семья","Çocuk ve aile"]),Rect2(28,452,302,86),open_family,Color("23864d"))
	place_button(surface,phrase(["Daily puzzle","لغز اليوم","Desafio diário","Пазл дня","Günün yapbozu"]),Rect2(342,452,302,86),daily_puzzle,Color("24576d"))
	if FileAccess.file_exists(SAVE):
		place_button(surface,w(1),Rect2(28,552,616,82),restore,Color("24576d"))
	else:
		place_button(surface,phrase(["Browse gallery","تصفح المعرض","Ver galeria","Галерея","Galeri"]),Rect2(28,552,616,82),show_gallery,Color("24576d"))
	if not photo_credits.is_empty():
		var credits=place_button(root,phrase(["Photo credits","حقوق الصور","Créditos","Авторы фото","Fotoğraf kaynakları"]),Rect2(170,1194,380,66),show_credits,Color("24576d"))
		credits.add_theme_font_size_override("font_size",22)
func open_family():
	kids_mode=true
	photos=family_photos.duplicate()
	image_index=0
	show_gallery()
func daily_puzzle():
	var date = Time.get_date_dict_from_system()
	image_index = (int(date.year)*372+int(date.month)*31+int(date.day))%photos.size()
	cols=6
	rows=4
	start(false)
func show_languages():
	screen = "languages"
	clear_screen(); panel()
	label(w(2),48)
	for code in WORDS:
		button({"en":"English","ar":"العربية","pt":"Português","ru":"Русский","tr":"Türkçe"}[code],func(): lang=code; show_home())
func light_surface(parent:Control,rect:Rect2):
	var p=Panel.new()
	p.position=rect.position
	p.size=rect.size
	var st=StyleBoxFlat.new()
	st.bg_color=Color("f5efe2")
	st.set_corner_radius_all(30)
	st.shadow_color=Color(0,0,0,0.24)
	st.shadow_size=12
	p.add_theme_stylebox_override("panel",st)
	parent.add_child(p)
	return p
func gallery_root(title:String,back:Callable):
	var root=Control.new()
	root.size=Vector2(720,1280)
	add_child(root)
	place_button(root,"‹",Rect2(24,24,76,76),back,Color("24576d"))
	var heading=place_label(root,title,Rect2(112,22,580,80),39,Color("fff0cf"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return root
func show_gallery():
	screen="gallery"
	clear_screen()
	var root=gallery_root(phrase(["Collections","المجموعات","Coleções","Коллекции","Koleksiyonlar"]),show_home)
	var surface=light_surface(root,Rect2(20,120,680,1130))
	var intro=place_label(surface,phrase(["Find your next puzzle","اختر لغزك القادم","Escolha seu puzzle","Выберите пазл","Yapbozunu seç"]),Rect2(24,15,632,60),30,Color("193b46"))
	intro.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(20,90)
	scroll.size=Vector2(640,1010)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	surface.add_child(scroll)
	var grid=GridContainer.new()
	grid.columns=2
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",18)
	scroll.add_child(grid)
	for i in range(photos.size()):
		var tile=Panel.new()
		tile.custom_minimum_size=Vector2(300,265)
		var st=StyleBoxFlat.new()
		st.bg_color=Color.WHITE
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
		if kids_mode:
			category=phrase(["Illustrations","رسومات","Ilustrações","Рисунки","Çizimler"])
		elif i<photo_credits.size() and str(photo_credits[i].get("category",""))=="flowers":
			category=phrase(["Flowers","الزهور","Flores","Цветы","Çiçekler"])
		var text=place_label(tile,category+"  •  "+str(i+1),Rect2(12,214,276,45),23,Color("193b46"))
		text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func difficulty():
	screen="difficulty"
	clear_screen()
	var root=gallery_root(w(3),show_gallery)
	var surface=light_surface(root,Rect2(20,120,680,1130))
	var preview=TextureRect.new()
	preview.texture=load(photos[image_index])
	preview.position=Vector2(20,20)
	preview.size=Vector2(640,355)
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	surface.add_child(preview)
	var heading=place_label(surface,phrase(["Choose your challenge","اختر مستوى التحدي","Escolha seu desafio","Выберите сложность","Zorluk seç"]),Rect2(20,390,640,60),32,Color("193b46"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var choices=[Vector2i(3,2),Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(20,10)]
	if kids_mode: choices=[Vector2i(2,2),Vector2i(3,2),Vector2i(4,3),Vector2i(6,4)]
	for i in range(choices.size()):
		var dims=choices[i]
		var b=place_button(surface,str(dims.x*dims.y)+" "+w(7),Rect2(20+(i%2)*325,470+floori(float(i)/2)*160,315,136),func(): cols=dims.x; rows=dims.y; start(false),Color("23864d") if i==1 else Color("24576d"))
		b.add_theme_font_size_override("font_size",32)
	var footer=place_label(surface,phrase(["Relax at your own pace","العب على راحتك","Jogue no seu ritmo","Играйте в своём темпе","Kendi hızında oyna"]),Rect2(20,975,640,80),26,Color("49616a"))
	footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func start(restoring:bool):
	screen="game"; clear_screen()
	tray_page=0
	preview_on=true
	tray_ids.clear()
	tex=load(photos[image_index]); cell=600.0/cols
	origin=Vector2(60,220)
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
			add_child(node); meshes.append(node)
			if not restoring:
				positions.append(Vector2.ZERO)
				locked.append(false)
			node.position=Vector2(positions[y*cols+x][0],positions[y*cols+x][1]) if restoring else positions[y*cols+x]
			positions[y*cols+x]=node.position
			var line=Line2D.new(); line.points=poly; line.closed=true; line.width=1.7; line.antialiased=true; line.default_color=Color(0.12,0.09,0.07,0.75); node.add_child(line)
			if not locked[y*cols+x]: tray_ids.append(y*cols+x)
			else: node.position=target(y*cols+x)
	if not restoring: tray_ids.shuffle()
	panel(); ui.position=Vector2(45,20); ui.size=Vector2(630,150)
	progress=label("",32)
	meter=ProgressBar.new()
	meter.max_value=cols*rows
	meter.show_percentage=false
	meter.custom_minimum_size=Vector2(0,14)
	ui.add_child(meter)
	var bar=HBoxContainer.new(); ui.add_child(bar)
	for entry in [[w(5),show_home],[w(4),hint]]:
		var b=Button.new(); b.text=entry[0]; b.custom_minimum_size=Vector2(295,65); style_button(b,Color("24576d")); bar.add_child(b); b.pressed.connect(entry[1])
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
func _draw():
	for y in range(0,1280,8):
		draw_rect(Rect2(0,y,720,8),Color("142d46").lerp(Color("071725"),float(y)/1280.0))
	if screen=="game":
		draw_rect(Rect2(origin-Vector2(14,14),Vector2(cols,rows)*cell+Vector2(28,28)),Color("805938"))
		draw_texture_rect(preload("res://art/ui/wood.svg"),Rect2(origin,Vector2(cols,rows)*cell),false)
		if preview_on: draw_texture_rect(tex,Rect2(origin,Vector2(cols,rows)*cell),false,Color(1,1,1,0.16))
		draw_rect(Rect2(28,760,664,360),Color("63472f"))
		draw_texture_rect(preload("res://art/ui/wood.svg"),Rect2(38,770,644,340),false,Color(0.8,0.75,0.68))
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
	if press and pos.y>180:
		var children=get_children(); children.reverse()
		for node in children:
			var i=meshes.find(node)
			if i>=0 and node.visible and not locked[i] and Geometry2D.is_point_in_polygon(pos-node.position,paths[i]):
				drag=i; offset=pos-node.position; move_child(node,get_child_count()-2); break
	if motion and drag>=0: meshes[drag].position=pos-offset
	if release and drag>=0:
		var i=drag; drag=-1
		if meshes[i].position.distance_to(target(i))<cell*0.35: lock_piece(i)
		else: layout_tray()
		positions[i]=meshes[i].position; save_game(); refresh()
func lock_piece(i:int):
	locked[i]=true; meshes[i].position=target(i); positions[i]=target(i); meshes[i].visible=true; move_child(meshes[i],0)
	tray_ids.erase(i)
	layout_tray()
func hint():
	var i=locked.find(false)
	if i>=0: lock_piece(i); save_game(); refresh()
func refresh():
	meter.value=locked.count(true)
	progress.text=w(6) if locked.count(true)==locked.size() else str(locked.count(true))+" / "+str(locked.size())+" "+w(7)
func save_game():
	if capture_mode: return
	var p=[]
	for v in positions: p.append([v.x,v.y])
	var f=FileAccess.open(SAVE,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"cols":cols,"rows":rows,"image":image_index,"positions":p,"locked":locked,"kids":kids_mode}))
func restore():
	var f=FileAccess.open(SAVE,FileAccess.READ)
	if not f: return
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary: return
	kids_mode=bool(d.get("kids",false))
	photos=family_photos.duplicate() if kids_mode else scenic_photos.duplicate()
	cols=int(d.get("cols",4)); rows=int(d.get("rows",3)); image_index=int(d.get("image",0)); positions=d.get("positions",[]); locked=d.get("locked",[])
	if positions.size()!=cols*rows or locked.size()!=cols*rows or image_index<0 or image_index>=photos.size(): return
	start(true)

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
func layout_tray():
	var across=maxi(1,floori(620.0/(cell*1.48)))
	var down=maxi(1,floori(310.0/(cell*1.48)))
	tray_size=across*down
	var pages=maxi(1,ceili(float(tray_ids.size())/tray_size))
	tray_page=clampi(tray_page,0,pages-1)
	for i in range(tray_ids.size()):
		var id=tray_ids[i]
		var visible_now=i>=tray_page*tray_size and i<(tray_page+1)*tray_size
		meshes[id].visible=visible_now
		if visible_now:
			var slot=i-tray_page*tray_size
			meshes[id].position=Vector2(55+(slot%across)*cell*1.48,790+floori(float(slot)/across)*cell*1.48)
			positions[id]=meshes[id].position
	if is_instance_valid(tray_label): tray_label.text=str(tray_page+1)+" / "+str(pages)
