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
var offset = Vector2.ZERO
var progress: Label
var image_index = 0
var photos = ["res://art/landscape.svg","res://art/coast.svg","res://art/garden.svg"]
func _ready():
	load_photo_catalog()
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
func w(i:int)->String: return WORDS[lang][i]
func clear_screen():
	drag = -1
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
	for state in ["normal","hover","pressed","focus"]:
		var st = StyleBoxFlat.new()
		st.bg_color = accent.lightened(0.1) if state == "hover" else (accent.darkened(0.15) if state == "pressed" else accent)
		st.set_corner_radius_all(24)
		st.set_border_width_all(2)
		st.border_color = accent.lightened(0.32)
		st.shadow_color = Color(0,0,0,0.32)
		st.shadow_size = 8
		st.shadow_offset = Vector2(0,5)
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
func show_home():
	screen = "home"
	clear_screen()
	panel()
	ui.position = Vector2(32,34)
	ui.size = Vector2(656,1210)
	ui.add_theme_constant_override("separation",16)
	var brand = label("JIGVANTA",66)
	brand.add_theme_color_override("font_color",Color("ffd67e"))
	label("JIGSAW PUZZLES",25)
	photo_card(ui,image_index,Vector2(650,430),show_gallery)
	var play = button("▶  "+w(0),show_gallery)
	play.custom_minimum_size.y = 102
	style_button(play,Color("23864d"))
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	ui.add_child(row)
	for item in [[phrase(["Gallery","المعرض","Galeria","Галерея","Galeri"]),show_gallery],[phrase(["Daily","يومي","Diário","День","Günlük"]),daily_puzzle]]:
		var b = Button.new()
		b.text = item[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 100
		style_button(b,Color("24576d"))
		row.add_child(b)
		b.pressed.connect(item[1])
	if FileAccess.file_exists(SAVE): button(w(1),restore)
	button(w(2)+"  •  "+lang.to_upper(),show_languages)
	if not photo_credits.is_empty(): button(phrase(["Photo credits","حقوق الصور","Créditos","Авторы фото","Fotoğraf kaynakları"]),show_credits)
func daily_puzzle():
	var date = Time.get_date_dict_from_system()
	image_index = (int(date.year)*372+int(date.month)*31+int(date.day))%photos.size()
	cols=6
	rows=4
	start(false)
func show_languages():
	screen = "languages"
	clear_screen(); panel()
	for code in WORDS:
		button({"en":"English","ar":"العربية","pt":"Português","ru":"Русский","tr":"Türkçe"}[code],func(): lang=code; show_home())
func show_gallery():
	screen = "gallery"
	clear_screen(); panel(); label(phrase(["Puzzle gallery","معرض الألغاز","Galeria","Галерея пазлов","Yapboz galerisi"]),40)
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(630,930)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	var grid = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",12)
	scroll.add_child(grid)
	for i in range(photos.size()):
		photo_card(grid,i,Vector2(300,250),func(): image_index=i; difficulty())
	button(w(5),show_home)
func difficulty():
	screen = "difficulty"
	clear_screen(); panel(); label(w(3),38)
	photo_card(ui,image_index,Vector2(630,270),show_gallery)
	for dims in [Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(15,10),Vector2i(20,10)]:
		button(str(dims.x*dims.y)+" "+w(7),func(): cols=dims.x; rows=dims.y; start(false))
	button(w(5),show_home)
func start(restoring:bool):
	screen="game"; clear_screen()
	tex=load(photos[image_index]); cell=600.0/cols
	origin=Vector2(60,190)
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
			add_child(node); meshes.append(node)
			if not restoring:
				positions.append(Vector2(60+randf_range(0,600-cell), 205+rows*cell+randf_range(0,maxf(10,900-205-rows*cell))))
				locked.append(false)
			node.position=Vector2(positions[y*cols+x][0],positions[y*cols+x][1]) if restoring else positions[y*cols+x]
			positions[y*cols+x]=node.position
			var line=Line2D.new(); line.points=poly; line.closed=true; line.width=1.5; line.default_color=Color(0,0,0,0.6); node.add_child(line)
	panel(); ui.position=Vector2(45,20); ui.size=Vector2(630,150)
	progress=label("",32)
	var bar=HBoxContainer.new(); ui.add_child(bar)
	for entry in [[w(5),show_home],[w(4),hint]]:
		var b=Button.new(); b.text=entry[0]; b.custom_minimum_size=Vector2(295,65); style_button(b,Color("24576d")); bar.add_child(b); b.pressed.connect(entry[1])
	refresh(); save_game(); queue_redraw()
func piece_polygon(x:int,y:int)->PackedVector2Array:
	var a=PackedVector2Array()
	var corners=[Vector2.ZERO,Vector2(cell,0),Vector2(cell,cell),Vector2(0,cell)]
	var signs=[0 if y==0 else -edge_sign(x,y-1,1),0 if x==cols-1 else edge_sign(x,y,0),0 if y==rows-1 else edge_sign(x,y,1),0 if x==0 else -edge_sign(x-1,y,0)]
	for side in range(4):
		var p:Vector2=corners[side]; var q:Vector2=corners[(side+1)%4]; var d=q-p; var normal=Vector2(d.y,-d.x).normalized()
		for j in range(25):
			var t=j/25.0; var bump=0.0
			if t>0.32 and t<0.68: bump=sin((t-0.32)/0.36*PI)*cell*0.19*signs[side]
			a.append(p+d*t+normal*bump)
	return a
func edge_sign(x:int,y:int,axis:int)->int: return 1 if (x*7+y*11+axis)%2==0 else -1
func target(i:int)->Vector2: return origin+Vector2(i%cols,floori(float(i)/cols))*cell
func _draw():
	for y in range(0,1280,8):
		draw_rect(Rect2(0,y,720,8),Color("142d46").lerp(Color("071725"),float(y)/1280.0))
	if screen=="game":
		draw_rect(Rect2(origin-Vector2(14,14),Vector2(cols,rows)*cell+Vector2(28,28)),Color("805938"))
		draw_rect(Rect2(origin,Vector2(cols,rows)*cell),Color("d9b88a"))
		draw_texture_rect(tex,Rect2(origin,Vector2(cols,rows)*cell),false,Color(1,1,1,0.16))
		for i in range(paths.size()):
			var p=PackedVector2Array()
			for v in paths[i]: p.append(v+target(i))
			p.append(p[0]); draw_polyline(p,Color("71563e"),1.0,true)
func _input(e):
	if screen!="game": return
	var press=false; var release=false; var motion=false; var pos=Vector2.ZERO
	if e is InputEventScreenTouch: press=e.pressed; release=not e.pressed; pos=e.position
	elif e is InputEventScreenDrag: motion=true; pos=e.position
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT: press=e.pressed; release=not e.pressed; pos=e.position
	elif e is InputEventMouseMotion: motion=true; pos=e.position
	else: return
	if press and pos.y>180:
		var children=get_children(); children.reverse()
		for node in children:
			var i=meshes.find(node)
			if i>=0 and not locked[i] and Geometry2D.is_point_in_polygon(pos-node.position,paths[i]):
				drag=i; offset=pos-node.position; move_child(node,get_child_count()-2); break
	if motion and drag>=0: meshes[drag].position=pos-offset
	if release and drag>=0:
		var i=drag; drag=-1
		if meshes[i].position.distance_to(target(i))<cell*0.35: lock_piece(i)
		else: meshes[i].position=meshes[i].position.clamp(Vector2(5,185),Vector2(710-cell,1190-cell))
		positions[i]=meshes[i].position; save_game(); refresh()
func lock_piece(i:int):
	locked[i]=true; meshes[i].position=target(i); positions[i]=target(i); move_child(meshes[i],0)
func hint():
	var i=locked.find(false)
	if i>=0: lock_piece(i); save_game(); refresh()
func refresh():
	progress.text=w(6) if locked.count(true)==locked.size() else str(locked.count(true))+" / "+str(locked.size())+" "+w(7)
func save_game():
	if capture_mode: return
	var p=[]
	for v in positions: p.append([v.x,v.y])
	var f=FileAccess.open(SAVE,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"cols":cols,"rows":rows,"image":image_index,"positions":p,"locked":locked}))
func restore():
	var f=FileAccess.open(SAVE,FileAccess.READ)
	if not f: return
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary: return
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
