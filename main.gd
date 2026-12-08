extends Control
const BoardSkin = preload("res://ui/board_skin.gd")
const SAVE = "user://puzzle.json"
const PRIVACY_URL = "https://mhmmad444410aa-ai.github.io/Privacy-Policies/jigvanta.html"
var ads_allowed=false
var ads_bridge: Object
var ads_screen=""
var ads_retry_clock=0.0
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
var loose_ids:Array=[]
var layout_extra:float=0.0
var screen_height:float=1280.0
var board_height:float=420.0
var preview_overlay:Control
var game_hud:Control
var saved_board_origin=Vector2.ZERO
var saved_cell:float=0.0
var board_clip:Control
var board_world:Node2D
var zoom_factor:float=1.0
var zoom_shift=Vector2.ZERO
var pan_active=false
var pan_last=Vector2.ZERO
var pan_mode=false
var preferred_guide=true
var chosen_language=""
var autosave_clock=0.0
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
	layout_direction=Control.LAYOUT_DIRECTION_LTR
	install_skin()
	load_rewards()
	load_photo_catalog()
	load_3d_art()
	scenic_photos=photos.duplicate()
	lang = chosen_language if WORDS.has(chosen_language) else OS.get_locale_language()
	if not WORDS.has(lang): lang = "en"
	capture_mode = "--capture" in OS.get_cmdline_user_args()
	if not capture_mode and OS.get_name()=="Android" and Engine.has_singleton("JigvantaAds"):
		ads_bridge=Engine.get_singleton("JigvantaAds")
		ads_bridge.setEnabled(ads_allowed)
		get_viewport().size_changed.connect(_ads_viewport_changed)
	show_home()
	if capture_mode: capture_screens.call_deferred()
func _ads_viewport_changed():
	if screen=="home":
		_refresh_ad_home.call_deferred()
func _refresh_ad_home():
	if screen=="home" and not capture_mode:
		show_home()
func sync_ads(force:bool=false):
	if not is_instance_valid(ads_bridge) or capture_mode: return
	var destination:String=screen
	if screen=="game" or screen=="victory":
		destination="classic_"+screen if play_mode=="classic" and not kids_mode else "protected_"+screen
	if force or destination!=ads_screen:
		ads_screen=destination
		ads_bridge.setScreen(destination)
func set_ads_allowed(allowed:bool):
	ads_allowed=allowed
	persist_rewards()
	if is_instance_valid(ads_bridge):
		ads_bridge.setEnabled(allowed)
		sync_ads(true)
	show_languages()
func request_ad_permission():
	if ads_allowed:
		set_ads_allowed(false)
		return
	var dialog=ConfirmationDialog.new()
	dialog.title=phrase(["Advertising preferences","تفضيلات الإعلانات","Preferências de anúncios","Настройки рекламы","Reklam tercihleri"])
	dialog.dialog_text=phrase(["I am an adult and agree to optional non-personalised Huawei Petal Ads. Device and ad event data may be processed. The game works without ads. Review the privacy policy before agreeing.","أنا بالغ وأوافق على إعلانات هواوي غير المخصصة والاختيارية. قد تُعالج بيانات الجهاز والإعلانات. تعمل اللعبة دون إعلانات. راجع سياسة الخصوصية قبل الموافقة.","Sou adulto e concordo com anúncios opcionais não personalizados da Huawei. Dados técnicos e eventos de anúncios podem ser tratados. O jogo funciona sem anúncios. Leia a política de privacidade.","Я совершеннолетний и согласен на необязательную неперсонализированную рекламу Huawei. Возможна обработка технических данных и событий рекламы. Игра работает без рекламы. Прочитайте политику конфиденциальности.","Yetişkinim ve isteğe bağlı kişiselleştirilmemiş Huawei reklamlarını kabul ediyorum. Cihaz ve reklam verileri işlenebilir. Oyun reklamsız çalışır. Gizlilik politikasını okuyun."])
	dialog.ok_button_text=phrase(["Agree","أوافق","Aceitar","Согласен","Kabul et"])
	add_child(dialog)
	dialog.confirmed.connect(func(): set_ads_allowed(true))
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(620,460))
func open_privacy_policy():
	OS.shell_open(PRIVACY_URL)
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
	view.size=Vector2(720,screen_height)
	view.configure(self)
func clear_screen():
	sync_ads()
	var visible_size:Vector2=get_viewport_rect().size
	screen_height=maxf(1280.0,visible_size.y)
	layout_extra=clampf(screen_height-1280.0,0.0,480.0) if screen=="game" else 0.0
	position=Vector2(maxf(0.0,(visible_size.x-720.0)*0.5),maxf(0.0,(visible_size.y-1280.0-layout_extra)*0.5) if screen=="game" else 0.0)
	board_height=358.0+layout_extra*0.48
	preview_overlay=null
	board_clip=null
	board_world=null
	game_hud=null
	pan_active=false
	drag = -1
	active_touch = -1
	for child in get_children():
		remove_child(child)
		child.queue_free()
	queue_redraw()
func panel():
	ui = VBoxContainer.new()
	ui.position = Vector2(45,50)
	ui.size = Vector2(630,screen_height-100)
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
func style_button(b:Button,accent:Color):
	var primary:bool=accent.g>accent.b
	var base=Color("d9ae67") if primary else Color("345448")
	var ink=Color("21392f") if primary else Color("fff8e9")
	b.add_theme_font_size_override("font_size",30)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(key,ink)
	b.add_theme_color_override("font_disabled_color",Color("b1b9ae"))
	b.add_theme_constant_override("outline_size",0)
	for state in ["normal","hover","pressed","focus","disabled"]:
		var st=StyleBoxFlat.new()
		st.bg_color=base.lightened(0.09) if state=="hover" else (base.darkened(0.16) if state=="pressed" else base)
		if state=="disabled": st.bg_color=Color("65776b")
		st.set_corner_radius_all(14)
		st.set_border_width_all(2)
		st.border_color=Color("9a733f") if primary else Color("597768")
		if state=="focus": st.border_color=Color("fff1c7")
		st.shadow_color=Color(0.10,0.15,0.11,0.20)
		st.shadow_size=4 if state=="normal" else 0
		st.shadow_offset=Vector2(0,3)
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: st.set_content_margin(side,5)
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
	if screen=="game" and not victory_shown: save_game()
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
	image_index=daily_index()
	cols=6
	rows=4
	start(false)
func show_languages():
	screen="languages"
	clear_screen()
	mount_screen(preload("res://ui/settings.tscn"))

func select_language(code:String):
	if not WORDS.has(code): return
	lang=code
	chosen_language=code
	persist_rewards()
	show_languages()

func daily_index()->int:
	var date=Time.get_date_dict_from_system()
	var pool:Array=[]
	for i in range(scenic_photos.size()):
		if not str(scenic_photos[i]).get_file().begins_with("expert_"): pool.append(i)
	if pool.is_empty(): return 0
	return int(pool[(int(date.year)*372+int(date.month)*31+int(date.day))%pool.size()])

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
	var back_button=place_button(root,phrase(["Back","رجوع","Voltar","Назад","Geri"]),Rect2(20,24,126,68),back,Color("24576d"))
	back_button.add_theme_font_size_override("font_size",24)
	var heading=place_label(root,title,Rect2(154,22,546,80),34,Color("f8f2df"))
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
	preview_on=preferred_guide
	zoom_factor=1.0
	zoom_shift=Vector2.ZERO
	pan_mode=false
	autosave_clock=0.0
	tray_ids.clear()
	tex=prepare_puzzle_texture(load(photos[image_index]))
	cell=minf(636.0/cols,board_height/rows)
	origin=Vector2((720-cols*cell)/2.0,220+(board_height-rows*cell)/2.0)
	tray_scale=maxf(1.0,70.0/cell) if cols*rows>=96 else 1.0
	if cols*rows>=300: preview_on=false
	paths.clear(); meshes.clear()
	make_board_layer()
	if not restoring:
		positions.clear()
		locked.clear()
		loose_ids.clear()
	for y in range(rows):
		for x in range(cols):
			var poly = piece_polygon(x,y)
			paths.append(poly)
			var uv=PackedVector2Array()
			for p in poly: uv.append((p+Vector2(x,y)*cell)/Vector2(cols*cell,rows*cell)*tex.get_size())
			var node=Polygon2D.new(); node.polygon=poly; node.uv=uv; node.texture=tex
			node.antialiased=true
			var depth_px:float=clampf(cell*0.025,0.8,3.0)
			var shadow=Polygon2D.new()
			shadow.polygon=poly
			shadow.antialiased=true
			shadow.color=Color(0.12,0.08,0.045,0.32)
			shadow.position=Vector2(2,3)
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
			if not locked[y*cols+x]:
				var id:int=y*cols+x
				if restoring and loose_ids.has(id):
					if saved_cell>0.0:
						node.position=origin+(node.position-saved_board_origin)*cell/saved_cell
					node.z_index=2
					positions[id]=node.position
					board_attach(id,node.position)
				else: tray_ids.append(id)
			else:
				node.position=target(y*cols+x)
				positions[y*cols+x]=node.position
				board_attach(y*cols+x,node.position)
				shadow.hide()
				depth.hide()
	if not restoring: tray_ids.shuffle()
	var hud=preload("res://ui/gameplay.tscn").instantiate()
	add_child(hud)
	game_hud=hud
	hud.configure(self)
	progress=hud.progress
	elapsed_label=hud.elapsed
	meter=hud.meter
	tray_label=hud.tray_label
	hud.home_requested.connect(show_home)
	hud.hint_requested.connect(hint)
	hud.page_requested.connect(func(delta:int): tray_page=maxi(0,tray_page+delta); layout_tray())
	hud.preview_requested.connect(show_reference)
	hud.edges_requested.connect(func(): edge_only=not edge_only; tray_page=0; layout_tray())
	hud.shuffle_requested.connect(func(): tray_ids.shuffle(); layout_tray())
	hud.zoom_requested.connect(change_zoom)
	hud.pan_requested.connect(func(): pan_mode=not pan_mode; hud.update_zoom(self))
	board_world.queue_redraw()
	layout_tray()
	refresh(); save_game(); queue_redraw()
func prepare_puzzle_texture(source:Texture2D)->Texture2D:
	# Crop proportionally instead of stretching photographs into the selected grid.
	var img:Image=source.get_image()
	if img==null or img.is_empty(): return source
	if img.is_compressed() and img.decompress()!=OK: return source
	var ratio:float=float(cols)/float(rows)
	var width:int=img.get_width()
	var height:int=img.get_height()
	var crop_width:int=mini(width,maxi(1,roundi(float(height)*ratio)))
	var crop_height:int=mini(height,maxi(1,roundi(float(width)/ratio)))
	img=img.get_region(Rect2i((width-crop_width)/2,(height-crop_height)/2,crop_width,crop_height))
	if maxi(crop_width,crop_height)>1600:
		var factor:float=1600.0/float(maxi(crop_width,crop_height))
		img.resize(maxi(1,roundi(crop_width*factor)),maxi(1,roundi(crop_height*factor)),Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)

func make_board_layer():
	board_clip=Control.new()
	board_clip.position=Vector2(24,198)
	board_clip.size=Vector2(672,board_height+44)
	board_clip.clip_contents=true
	board_clip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(board_clip)
	board_world=Node2D.new()
	board_world.set_script(preload("res://ui/zoom_board.gd"))
	board_clip.add_child(board_world)
	board_world.configure(self)
	update_board_transform()

func board_attach(id:int,logical:Vector2):
	var node:Polygon2D=meshes[id]
	if node.get_parent()!=board_world: node.reparent(board_world,false)
	node.position=logical
	node.scale=Vector2.ONE
	node.visible=true

func board_bounds()->Rect2:
	return Rect2(origin,Vector2(cols,rows)*cell)

func board_to_view(p:Vector2)->Vector2:
	return p*zoom_factor+zoom_shift

func view_to_board(p:Vector2)->Vector2:
	return (p-zoom_shift)/zoom_factor

func update_board_transform():
	var area:Rect2=board_bounds()
	var center:Vector2=area.get_center()
	var limits:Vector2=area.size*(zoom_factor-1.0)*0.5
	var normal:Vector2=center*(1.0-zoom_factor)
	zoom_shift=zoom_shift.clamp(normal-limits,normal+limits)
	board_world.position=zoom_shift-board_clip.position
	board_world.scale=Vector2.ONE*zoom_factor
	if is_instance_valid(game_hud): game_hud.update_zoom(self)

func change_zoom(delta:int):
	if drag>=0: return
	var center:Vector2=board_bounds().get_center()
	var logical:Vector2=view_to_board(center)
	zoom_factor=1.0 if delta==0 else clampf(zoom_factor+float(delta)*0.5,1.0,3.0)
	zoom_shift=center-logical*zoom_factor
	if zoom_factor==1.0:
		pan_mode=false
		zoom_shift=Vector2.ZERO
	update_board_transform()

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
	if screen!="game" or is_instance_valid(preview_overlay): return
	var press=false
	var release=false
	var motion=false
	var pos=Vector2.ZERO
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		press=e.pressed
		release=not e.pressed
		pos=get_global_transform_with_canvas().affine_inverse()*e.position
	elif e is InputEventMouseMotion:
		motion=true
		pos=get_global_transform_with_canvas().affine_inverse()*e.position
	else: return
	if press and (board_clip.get_rect().has_point(pos) or Rect2(24,756+layout_extra*0.48,672,368+layout_extra*0.52).has_point(pos)):
		var in_board:bool=board_clip.get_rect().has_point(pos)
		if pan_mode and in_board and zoom_factor>1.0:
			pan_active=true
			pan_last=pos
			get_viewport().set_input_as_handled()
			return
		var candidates:Array=loose_ids.duplicate()
		candidates.reverse()
		candidates.append_array(tray_ids)
		for id in candidates:
			var node:Polygon2D=meshes[id]
			if not node.visible or locked[id]: continue
			var on_board:bool=node.get_parent()==board_world
			if on_board and not in_board: continue
			var local:Vector2=view_to_board(pos)-node.position if on_board else (pos-node.position)/node.scale
			if not Geometry2D.is_point_in_polygon(local,paths[id]) and not Rect2(Vector2(-3,-3),Vector2(cell+6,cell+6)).has_point(local): continue
			drag=id
			offset=local
			if on_board: node.reparent(self,false)
			node.scale=Vector2.ONE*(zoom_factor if in_board else tray_scale)
			node.position=pos-offset*node.scale
			node.z_index=10
			node.get_node("PieceShadow").position=Vector2(4,6)
			node.get_node("PieceShadow").color.a=0.40
			get_viewport().set_input_as_handled()
			break
		if drag<0 and in_board and zoom_factor>1.0:
			pan_active=true
			pan_last=pos
			get_viewport().set_input_as_handled()
	if motion and pan_active:
		zoom_shift+=pos-pan_last
		pan_last=pos
		update_board_transform()
		get_viewport().set_input_as_handled()
	elif motion and drag>=0:
		var node:Polygon2D=meshes[drag]
		node.scale=Vector2.ONE*(zoom_factor if board_clip.get_rect().has_point(pos) else tray_scale)
		node.position=pos-offset*node.scale
		get_viewport().set_input_as_handled()
	if release and pan_active:
		pan_active=false
		get_viewport().set_input_as_handled()
	elif release and drag>=0:
		var id:int=drag
		drag=-1
		var node:Polygon2D=meshes[id]
		node.get_node("PieceShadow").position=Vector2(2,3)
		node.get_node("PieceShadow").color.a=0.32
		var logical:Vector2=view_to_board(pos)-offset
		if board_clip.get_rect().has_point(pos) and logical.distance_to(target(id))<cell*0.52:
			lock_piece(id)
		elif board_clip.get_rect().has_point(pos) and board_bounds().grow(cell*0.30).has_point(logical+Vector2.ONE*cell*0.5):
			tray_ids.erase(id)
			loose_ids.erase(id)
			loose_ids.append(id)
			node.z_index=2
			logical=logical.clamp(origin-Vector2.ONE*cell*0.15,origin+Vector2(cols-1,rows-1)*cell+Vector2.ONE*cell*0.15)
			board_attach(id,logical)
			positions[id]=logical
			layout_tray()
		else:
			loose_ids.erase(id)
			if not tray_ids.has(id): tray_ids.append(id)
			node.z_index=0
			tray_page=maxi(0,floori(float(tray_ids.find(id))/maxi(1,tray_size)))
			layout_tray()
		save_game()
		refresh()
		get_viewport().set_input_as_handled()

func show_reference():
	if is_instance_valid(preview_overlay): return
	preview_overlay=Control.new()
	preview_overlay.size=Vector2(720,1280+layout_extra)
	preview_overlay.z_index=30
	preview_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(preview_overlay)
	var shade=ColorRect.new()
	shade.color=Color(0.07,0.13,0.10,0.94)
	shade.size=preview_overlay.size
	preview_overlay.add_child(shade)
	var heading=place_label(preview_overlay,phrase(["Reference image","الصورة المرجعية","Imagem de referência","Образец","Örnek resim"]),Rect2(20,55,680,70),38,Color("fff5df"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var pic=TextureRect.new()
	pic.texture=tex
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.position=Vector2(24,145)
	pic.size=Vector2(672,730+layout_extra)
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	preview_overlay.add_child(pic)
	var toggle=place_button(preview_overlay,phrase(["Board guide","دليل اللوحة","Guia do tabuleiro","Подсказка на поле","Tahta kılavuzu"])+": "+("✓" if preview_on else "×"),Rect2(24,920+layout_extra,672,90),func(): preview_on=not preview_on; board_world.queue_redraw(); preview_overlay.queue_free(); preview_overlay=null,Color("24576d"))
	toggle.add_theme_font_size_override("font_size",29)
	place_button(preview_overlay,phrase(["Continue puzzle","متابعة اللغز","Continuar","Продолжить","Devam et"]),Rect2(24,1030+layout_extra,672,96),func(): preview_overlay.queue_free(); preview_overlay=null,Color("23864d"))

func progress_text()->String:
	var done:int=locked.count(true)
	var total:int=locked.size()
	if lang=="ar": return str(done)+" من "+str(total)+" قطعة"
	return str(done)+" / "+str(total)+" "+w(7)

func lock_piece(i:int):
	loose_ids.erase(i)
	locked[i]=true
	board_attach(i,target(i))
	meshes[i].z_index=0
	positions[i]=target(i)
	board_world.move_child(meshes[i],0)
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
	if not locked.is_empty() and locked.count(true)==locked.size():
		for node in meshes: node.hide()
		board_world.queue_redraw()
	meter.value=locked.count(true)
	progress.text=w(6) if locked.count(true)==locked.size() else progress_text()
	if locked.count(true)==locked.size() and not victory_shown and not capture_mode:
		victory_shown=true
		register_completion()
		show_victory.call_deferred()
func save_game():
	if capture_mode: return
	var p=[]
	for v in positions: p.append([v.x,v.y])
	var f=FileAccess.open(SAVE,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"cols":cols,"rows":rows,"image":image_index,"positions":p,"locked":locked,"kids":kids_mode,"mode":play_mode,"elapsed":elapsed_seconds,"hints":hints_used,"loose":loose_ids,"board_origin":[origin.x,origin.y],"cell":cell}))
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
	loose_ids=d.get("loose",[])
	var old_origin:Array=d.get("board_origin",[0.0,0.0])
	saved_board_origin=Vector2(float(old_origin[0]),float(old_origin[1]))
	saved_cell=float(d.get("cell",0.0))
	start(true)
	elapsed_seconds=float(d.get("elapsed",0.0))
	hints_used=int(d.get("hints",0))
	save_game()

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

func verify_touch_scroll(scroll:ScrollContainer)->bool:
	await get_tree().process_frame
	await get_tree().process_frame
	var base:Vector2=scroll.get_global_transform_with_canvas()*Vector2(scroll.size.x*0.45,scroll.size.y*0.70)
	var touch=InputEventScreenTouch.new()
	touch.index=0
	touch.pressed=true
	touch.position=base
	get_viewport().push_input(touch, true)
	var move=InputEventScreenDrag.new()
	move.index=0
	move.position=base-Vector2(0,180)
	move.relative=Vector2(0,-180)
	get_viewport().push_input(move, true)
	touch.pressed=false
	touch.position=move.position
	get_viewport().push_input(touch, true)
	await get_tree().process_frame
	if scroll.scroll_vertical<50: return false
	var after:int=scroll.scroll_vertical
	touch.pressed=true
	touch.position=base-Vector2(0,180)
	get_viewport().push_input(touch, true)
	move.position=base
	move.relative=Vector2(0,180)
	get_viewport().push_input(move, true)
	touch.pressed=false
	touch.position=base
	get_viewport().push_input(touch, true)
	await get_tree().process_frame
	return scroll.scroll_vertical<after-30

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
	var home_scroll=find_child("HomeScroll",true,false)
	if not is_instance_valid(home_scroll) or not await verify_touch_scroll(home_scroll):
		push_error("Home touch scroll failed")
		get_tree().quit(57)
		return
	show_languages()
	await capture_frame("20-settings-en")
	var settings_scroll=find_child("SettingsScroll",true,false)
	if not is_instance_valid(settings_scroll) or not await verify_touch_scroll(settings_scroll):
		push_error("Settings touch scroll failed")
		get_tree().quit(58)
		return
	if find_child("SettingsSound",true,false)==null or find_child("SettingsBack",true,false)==null:
		push_error("Settings controls missing")
		get_tree().quit(41)
		return
	lang="ar"
	show_languages()
	await capture_frame("20-settings-ar")
	lang="en"
	show_home()
	show_gallery()
	await capture_frame("02-gallery")
	var gallery_scroll=find_child("GalleryScroll",true,false)
	if not is_instance_valid(gallery_scroll) or not await verify_touch_scroll(gallery_scroll):
		push_error("Gallery touch scroll failed")
		get_tree().quit(51)
		return
	await capture_frame("22-gallery-scroll")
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
	var loose_id:int=tray_ids[0]
	var piece:Polygon2D=meshes[loose_id]
	var centre=Vector2.ONE*cell*0.5
	var from:Vector2=piece.to_global(centre)
	var wrong_target:Vector2=target((loose_id+2)%meshes.size())+centre
	var pe=InputEventMouseButton.new()
	pe.button_index=MOUSE_BUTTON_LEFT
	pe.pressed=true
	pe.position=from
	_input(pe)
	var me=InputEventMouseMotion.new()
	me.position=wrong_target
	_input(me)
	pe.pressed=false
	pe.position=wrong_target
	_input(pe)
	if not loose_ids.has(loose_id) or tray_ids.has(loose_id) or locked[loose_id]:
		push_error("Free placement regression")
		get_tree().quit(31)
		return
	await capture_frame("18-free-placement")
	show_reference()
	await capture_frame("19-reference")
	preview_overlay.free()
	preview_overlay=null
	for i in range(16):
		hint()
	if locked.count(true) != 24:
		get_tree().quit(6)
		return
	for id in range(meshes.size()):
		if meshes[id].get_parent()!=board_world or meshes[id].position.distance_to(target(id))>0.01:
			push_error("Completed piece position mismatch")
			get_tree().quit(54)
			return
	await capture_frame("05-completed")
	# Check every UV against the intended location in the cropped texture.
	for id in range(meshes.size()):
		var node:Polygon2D=meshes[id]
		if node.uv.size()!=paths[id].size() or node.texture!=tex:
			push_error("Completed texture/UV missing")
			get_tree().quit(55)
			return
		var grid=Vector2(id%cols,floori(float(id)/cols))
		for j in range(node.uv.size()):
			var expected:Vector2=(paths[id][j]+grid*cell)/Vector2(cols*cell,rows*cell)*tex.get_size()
			if node.uv[j].distance_to(expected)>0.1:
				push_error("Completed UV mapping mismatch")
				get_tree().quit(56)
				return
	var rendered:Image=get_viewport().get_texture().get_image()
	# Independent GPU-rendered reference: same viewport color pipeline and exact board rectangle.
	var reference=TextureRect.new()
	reference.texture=tex
	reference.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	reference.stretch_mode=TextureRect.STRETCH_SCALE
	reference.position=origin
	reference.size=Vector2(cols,rows)*cell
	reference.z_index=25
	reference.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(reference)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var expected_render:Image=get_viewport().get_texture().get_image()
	reference.free()
	var good:int=0
	var original:Image=tex.get_image()
	var cpu_good:int=0
	for y in range(4):
		for x in range(6):
			var uv=Vector2((x+0.5)/6.0,(y+0.5)/4.0)
			var point=Vector2i(get_global_transform_with_canvas()*(origin+uv*Vector2(cols,rows)*cell))
			var actual:Color=rendered.get_pixelv(point)
			var expected:Color=expected_render.get_pixelv(point)
			var cpu:Color=original.get_pixelv(Vector2i(uv*Vector2(original.get_size())))
			if absf(actual.r-expected.r)+absf(actual.g-expected.g)+absf(actual.b-expected.b)<0.12: good+=1
			if absf(actual.r-cpu.r)+absf(actual.g-cpu.g)+absf(actual.b-cpu.b)<0.25: cpu_good+=1
	print("Completed visual comparison GPU: ",good,"/24; source CPU diagnostic: ",cpu_good,"/24")
	if good<22:
		push_error("Completed GPU visual comparison failed: "+str(good))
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
		if not await verify_touch_scroll(level_scroll):
			push_error("Difficulty touch scroll failed")
			get_tree().quit(52)
			return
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
		if drag!=id:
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
		if count==500:
			change_zoom(1)
			change_zoom(1)
			if zoom_factor!=2.0 or board_world.scale!=Vector2(2,2):
				get_tree().quit(42)
				return
			await capture_frame("21-zoom-500")
			pan_mode=true
			var old_shift:Vector2=zoom_shift
			var panner=InputEventMouseButton.new()
			panner.button_index=MOUSE_BUTTON_LEFT
			panner.pressed=true
			panner.position=get_global_transform_with_canvas()*board_clip.get_rect().get_center()
			_input(panner)
			var slide=InputEventMouseMotion.new()
			slide.position=panner.position+Vector2(45,65)
			_input(slide)
			panner.pressed=false
			panner.position=slide.position
			_input(panner)
			if zoom_shift.y<=old_shift.y+20 or zoom_shift.x<=old_shift.x+20:
				push_error("Board pan failed")
				get_tree().quit(53)
				return
			await capture_frame("23-board-pan")
			var point:Vector2=target(id)
			if view_to_board(board_to_view(point)).distance_to(point)>0.01:
				get_tree().quit(43)
				return
			change_zoom(0)
			if zoom_factor!=1.0 or zoom_shift.length()>0.01:
				get_tree().quit(44)
				return
		print("Verified expert puzzle: ",count," pieces, drag/snap, 10 locked")
	get_tree().quit()

func show_credits():
	screen = "credits"
	clear_screen()
	panel()
	label({"en":"Photo credits","ar":"حقوق الصور","pt":"Créditos","ru":"Авторы фото","tr":"Fotoğraf kaynakları"}[lang],38)
	var scroll = preload("res://ui/touch_scroll.gd").new()
	scroll.custom_minimum_size = Vector2(630,screen_height-320)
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
	var down=maxi(1,floori((310.0+layout_extra*0.52)/(display_cell*1.48)))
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
			meshes[id].position=Vector2((720.0-row_width)*0.5+float(slot%across)*pitch,940.0+layout_extra*0.74-total_height*0.5+float(row_index)*pitch)
			positions[id]=meshes[id].position
	if is_instance_valid(tray_label):
		tray_label.text=phrase(["Page","صفحة","Página","Страница","Sayfa"])+" "+str(tray_page+1)+(" من " if lang=="ar" else " / ")+str(pages)+"  •  "+str(displayed.size())+" "+w(7)
	if is_instance_valid(game_hud): game_hud.update_state(self,pages)

func show_victory():
	screen="victory"
	clear_screen()
	mount_screen(preload("res://ui/victory.tscn"))
	if victory_shown and not capture_mode and ads_allowed and play_mode=="classic" and is_instance_valid(ads_bridge):
		await get_tree().create_timer(1.5).timeout
		if screen=="victory" and play_mode=="classic" and ads_allowed:
			ads_bridge.puzzleCompleted()
func is_edge(id:int)->bool:
	var x=id%cols
	var y=floori(float(id)/cols)
	return x==0 or y==0 or x==cols-1 or y==rows-1
func _process(delta:float):
	if ads_allowed and is_instance_valid(ads_bridge) and not capture_mode:
		ads_retry_clock+=delta
		if ads_retry_clock>=60.0:
			ads_retry_clock=0.0
			sync_ads(true)
	if screen=="game" and not victory_shown and not is_instance_valid(preview_overlay) and is_instance_valid(elapsed_label):
		elapsed_seconds+=delta
		autosave_clock+=delta
		if autosave_clock>=15.0 and drag<0:
			autosave_clock=0.0
			save_game()
		var seconds=int(elapsed_seconds)
		elapsed_label.text="%02d:%02d" % [seconds/60,seconds%60]

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_PAUSED and screen=="game" and not victory_shown:
		save_game()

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
		preferred_guide=bool(data.get("guide",true))
		chosen_language=str(data.get("language",""))
		ads_allowed=bool(data.get("ads_allowed",false))
		for record in rewards.values():
			earned_stars+=int(record.get("stars",0))
func persist_rewards():
	if capture_mode: return
	var file=FileAccess.open("user://rewards.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"records":rewards,"sound":sound_enabled,"guide":preferred_guide,"language":chosen_language,"ads_allowed":ads_allowed}))
func register_completion():
	var key=photos[image_index]+":"+str(cols)+"x"+str(rows)
	var stars=3 if hints_used==0 else (2 if hints_used<=maxi(1,cols*rows/4) else 1)
	var old=rewards.get(key,{})
	var previous=int(old.get("stars",0))
	earned_stars+=maxi(0,stars-previous)
	rewards[key]={"stars":maxi(stars,previous),"best_seconds":minf(float(old.get("best_seconds",elapsed_seconds)),elapsed_seconds)}
	persist_rewards()
