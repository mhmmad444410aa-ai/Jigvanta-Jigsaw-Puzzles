extends Control
const BoardSkin = preload("res://ui/board_skin.gd")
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
var tray_scale:float=1.0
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
func mount_screen(scene_resource:PackedScene):
	var view=scene_resource.instantiate()
	add_child(view)
	view.configure(self)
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
			skin.modulate_color=Color(0.72,0.72,0.72) if state=="pressed" else (Color(1.05,1.05,1.05) if state=="hover" else Color.WHITE)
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
	mount_screen(preload("res://ui/home.tscn"))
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
func populate_header(root:Control,title:String,back:Callable):
	place_button(root,"‹",Rect2(24,24,76,76),back,Color("24576d"))
	var heading=place_label(root,title,Rect2(112,22,580,80),39,Color("f8f2df"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
func show_gallery():
	screen="gallery"
	clear_screen()
	mount_screen(preload("res://ui/gallery.tscn"))
func difficulty():
	screen="difficulty"
	clear_screen()
	mount_screen(preload("res://ui/difficulty.tscn"))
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
	tray_scale=maxf(1.0,64.0/cell) if cols*rows>=300 else 1.0
	if cols*rows>=300: preview_on=false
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
			var depth_px:float=clampf(cell*0.035,1.5,5.0)
			var shadow=Polygon2D.new()
			shadow.polygon=poly
			shadow.antialiased=true
			shadow.color=Color(0.12,0.08,0.045,0.32)
			shadow.position=Vector2(3,6)
			shadow.show_behind_parent=true
			shadow.name="PieceShadow"
			var ambient=Polygon2D.new()
			ambient.polygon=poly
			ambient.antialiased=true
			ambient.color=Color(0.08,0.05,0.03,0.14)
			ambient.position=Vector2(2,3)
			ambient.show_behind_parent=true
			shadow.add_child(ambient)
			node.add_child(shadow)
			var depth=Polygon2D.new()
			depth.name="PieceDepth"
			depth.polygon=poly
			depth.antialiased=true
			depth.color=Color("8b6544")
			depth.position=Vector2(0,depth_px)
			depth.show_behind_parent=true
			node.add_child(depth)
			add_child(node); meshes.append(node)
			if not restoring:
				positions.append(Vector2.ZERO)
				locked.append(false)
			node.position=Vector2(positions[y*cols+x][0],positions[y*cols+x][1]) if restoring else positions[y*cols+x]
			positions[y*cols+x]=node.position
			var line=Line2D.new(); line.points=poly; line.closed=true; line.width=clampf(cell*0.012,0.65,1.6); line.antialiased=true; line.default_color=Color(0.18,0.12,0.08,0.66); node.add_child(line)
			var bevel=Line2D.new(); bevel.points=poly; bevel.closed=true; bevel.width=clampf(cell*0.009,0.55,1.2); bevel.antialiased=true; bevel.position=Vector2(0,-0.7); bevel.default_color=Color(1,0.97,0.87,0.62); node.add_child(bevel)
			if not locked[y*cols+x]: tray_ids.append(y*cols+x)
			else:
				node.position=target(y*cols+x)
				shadow.hide()
				depth.hide()
	if not restoring: tray_ids.shuffle()
	var hud=preload("res://ui/gameplay.tscn").instantiate()
	add_child(hud)
	hud.configure(self)
	progress=hud.progress
	elapsed_label=hud.elapsed
	meter=hud.meter
	tray_label=hud.tray_label
	hud.home_requested.connect(show_home)
	hud.hint_requested.connect(hint)
	hud.page_requested.connect(func(delta:int): tray_page=maxi(0,tray_page+delta); layout_tray())
	hud.preview_requested.connect(func(): preview_on=not preview_on; queue_redraw())
	hud.edges_requested.connect(func(): edge_only=not edge_only; tray_page=0; layout_tray())
	hud.shuffle_requested.connect(func(): tray_ids.shuffle(); layout_tray())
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
	BoardSkin.paint(self,self)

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
			if i>=0 and node.visible and not locked[i] and Geometry2D.is_point_in_polygon(node.to_local(pos),paths[i]):
				drag=i
				offset=node.to_local(pos)
				node.scale=Vector2.ONE
				node.position=pos-offset
				node.z_index=10
				node.get_node("PieceShadow").position=Vector2(7,11)
				node.get_node("PieceShadow").color.a=0.43
				break
	if motion and drag>=0: meshes[drag].position=pos-offset
	if release and drag>=0:
		var i=drag; drag=-1
		meshes[i].z_index=0
		meshes[i].get_node("PieceShadow").position=Vector2(3,6)
		meshes[i].get_node("PieceShadow").color.a=0.32
		if meshes[i].position.distance_to(target(i))<cell*(0.55 if cols*rows>=300 else 0.35): lock_piece(i)
		else: layout_tray()
		positions[i]=meshes[i].position; save_game(); refresh()
func lock_piece(i:int):
	locked[i]=true; meshes[i].scale=Vector2.ONE; meshes[i].position=target(i); positions[i]=target(i); meshes[i].visible=true; move_child(meshes[i],0)
	var shadow=meshes[i].get_node_or_null("PieceShadow")
	if shadow: shadow.hide()
	var depth=meshes[i].get_node_or_null("PieceDepth")
	if depth: depth.hide()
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
	if cols<2 or rows<2 or cols>25 or rows>20 or cols*rows>500: return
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
	if not has_node("GameplayHUD") or not is_instance_valid(meter):
		push_error("Gameplay HUD did not mount")
		get_tree().quit(13)
		return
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
	hints_used=0
	show_victory()
	await capture_frame("12-victory-three-stars")
	hints_used=1
	show_victory()
	await capture_frame("12-victory-two-stars")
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
		show_gallery()
		await capture_frame("13-gallery-"+code)
		cols=3
		rows=2
		start(false)
		await capture_frame("14-gameplay-"+code)
		show_victory()
		await capture_frame("15-victory-"+code)
	lang="en"
	show_home()
	open_mode("classic")
	image_index=photos.size()-1
	difficulty()
	var level_scroll=find_child("ExpertScroll",true,false)
	if is_instance_valid(level_scroll):
		await get_tree().process_frame
		level_scroll.scroll_vertical=1000
	await capture_frame("16-expert-difficulty")
	for dims in [Vector2i(20,15),Vector2i(25,16),Vector2i(25,20)]:
		cols=dims.x
		rows=dims.y
		start(false)
		var count:int=cols*rows
		if meshes.size()!=count or tray_scale<=1.0 or tray_size>=count or preview_on:
			push_error("Expert layout failed")
			get_tree().quit(21)
			return
		for poly in paths:
			if Geometry2D.triangulate_polygon(poly).is_empty():
				push_error("Expert piece geometry failed")
				get_tree().quit(22)
				return
		# Verify actual drag coordinate conversion and correct snapping on a visible tray piece.
		var id:int=tray_ids[0]
		var node:Polygon2D=meshes[id]
		var local_center=Vector2(cell*0.5,cell*0.5)
		var press_event=InputEventMouseButton.new()
		press_event.button_index=MOUSE_BUTTON_LEFT
		press_event.pressed=true
		press_event.position=node.to_global(local_center)
		_input(press_event)
		if drag!=id or node.scale!=Vector2.ONE:
			push_error("Expert drag did not start")
			get_tree().quit(23)
			return
		var motion_event=InputEventMouseMotion.new()
		motion_event.position=target(id)+local_center
		_input(motion_event)
		var release_event=InputEventMouseButton.new()
		release_event.button_index=MOUSE_BUTTON_LEFT
		release_event.pressed=false
		release_event.position=motion_event.position
		_input(release_event)
		if not locked[id] or node.position.distance_to(target(id))>0.01:
			push_error("Expert snap failed")
			get_tree().quit(24)
			return
		for i in range(9): hint()
		if locked.count(true)!=10:
			get_tree().quit(25)
			return
		await capture_frame("17-expert-"+str(count))
		print("Verified expert puzzle: ",count," pieces, drag/snap, 10 locked")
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
	var icons=Label.new()
	icons.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	icons.text="Tabler Icons — Paweł Kuna — MIT\nhttps://github.com/tabler/tabler-icons\n"
	list.add_child(icons)
	button(w(5),show_home)

func layout_tray():
	var displayed=tray_ids.filter(func(id): return not edge_only or is_edge(id))
	if displayed.is_empty() and edge_only:
		edge_only=false
		displayed=tray_ids.duplicate()
	for id in tray_ids: meshes[id].hide()
	var display_cell:float=cell*tray_scale
	var across=maxi(1,floori(620.0/(display_cell*1.48)))
	var down=maxi(1,floori(310.0/(display_cell*1.48)))
	tray_size=across*down
	var pages=maxi(1,ceili(float(displayed.size())/tray_size))
	tray_page=clampi(tray_page,0,pages-1)
	for i in range(displayed.size()):
		var id=displayed[i]
		var visible_now=i>=tray_page*tray_size and i<(tray_page+1)*tray_size
		meshes[id].visible=visible_now
		if visible_now:
			var slot=i-tray_page*tray_size
			var count_on_page:int=mini(tray_size,displayed.size()-tray_page*tray_size)
			var visible_rows:int=ceili(float(count_on_page)/across)
			var row_index:int=floori(float(slot)/across)
			var row_count:int=mini(across,count_on_page-row_index*across)
			var pitch:float=display_cell*1.48
			var row_width:float=display_cell+float(row_count-1)*pitch
			var total_height:float=display_cell+float(visible_rows-1)*pitch
			meshes[id].scale=Vector2(tray_scale,tray_scale)
			meshes[id].position=Vector2((720.0-row_width)*0.5+float(slot%across)*pitch,940.0-total_height*0.5+float(row_index)*pitch)
			positions[id]=meshes[id].position
	if is_instance_valid(tray_label): tray_label.text=str(tray_page+1)+" / "+str(pages)+"  •  "+str(displayed.size())+" "+w(7)

func show_victory():
	screen="victory"
	clear_screen()
	mount_screen(preload("res://ui/victory.tscn"))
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
