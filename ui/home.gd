extends Control
var app: Control
const IVORY=Color("fff5df")
const INK=Color("243b35")
const GOLD=Color("d8aa66")

func configure(owner_app: Control):
	app=owner_app
	var backdrop=ColorRect.new()
	backdrop.color=Color("eee5d3")
	backdrop.size=Vector2(720,1280)
	backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	var header=surface(self,Rect2(0,0,720,146),Color("243b35"),0)
	image_at(header,"res://art/ui/emblem.svg",Rect2(22,20,104,104),false)
	var brand=app.place_label(header,"Jigvanta",Rect2(140,19,435,76),58,IVORY)
	brand.add_theme_color_override("font_shadow_color",Color("152923"))
	brand.add_theme_constant_override("shadow_offset_y",3)
	app.place_label(header,app.phrase(["JIGSAW PUZZLES","ألغاز تركيب الصور","QUEBRA-CABEÇAS","ПАЗЛЫ","YAPBOZLAR"]),Rect2(143,91,414,32),20,Color("e3c69d"))
	var settings=app.place_button(header,"",Rect2(610,39,78,72),app.show_languages,Color("24576d"))
	settings.icon=preload("res://art/ui/settings.svg")
	settings.expand_icon=true
	settings.add_theme_constant_override("icon_max_width",42)
	var hero=surface(self,Rect2(24,164,672,378),Color("243b35"),26)
	var date=Time.get_date_dict_from_system()
	var daily_index:int=(int(date.year)*372+int(date.month)*31+int(date.day))%app.scenic_photos.size()
	image_at(hero,app.scenic_photos[daily_index],Rect2(8,8,656,238),true)
	var title=app.place_label(hero,app.phrase(["Daily puzzle","لغز اليوم","Desafio diário","Пазл дня","Günün yapbozu"]),Rect2(24,252,380,58),36,IVORY)
	var detail=app.place_label(hero,"24 "+app.w(7),Rect2(26,312,300,40),24,Color("e3c69d"))
	var play=app.place_button(hero,app.w(0),Rect2(422,268,226,82),app.daily_puzzle,Color("23864d"))
	play.add_theme_font_size_override("font_size",32)
	var heading=app.place_label(self,app.phrase(["Choose your collection","اختر مجموعتك","Escolha sua coleção","Выберите коллекцию","Koleksiyonunu seç"]),Rect2(27,552,666,62),32,INK)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	mode_card(Rect2(24,620,328,268),app.family_photos[0],app.phrase(["Kids","الأطفال","Crianças","Дети","Çocuklar"]),"4–12 "+app.w(7),"kids")
	mode_card(Rect2(368,620,328,268),app.family_photos[1],app.phrase(["Family","العائلة","Família","Семья","Aile"]),"12–96 "+app.w(7),"family")
	mode_card(Rect2(24,904,672,202),app.scenic_photos[mini(1,app.scenic_photos.size()-1)],app.phrase(["Classic","كلاسيكي","Clássico","Классика","Klasik"]),"24–500 "+app.w(7),"classic")
	var resume=app.place_button(self,app.w(1),Rect2(24,1124,672,82),app.restore,Color("24576d"))
	resume.disabled=not FileAccess.file_exists(app.SAVE)
	var credits=Button.new()
	credits.text=app.phrase(["Photo credits","حقوق الصور","Créditos","Авторы фото","Fotoğraf kaynakları"])
	credits.flat=true
	credits.position=Vector2(180,1215)
	credits.size=Vector2(360,48)
	credits.add_theme_color_override("font_color",INK)
	credits.add_theme_color_override("font_hover_color",INK)
	credits.add_theme_font_size_override("font_size",20)
	add_child(credits)
	credits.pressed.connect(app.show_credits)

func surface(parent:Control,rect:Rect2,color:Color,radius:int)->Panel:
	var p=Panel.new()
	p.position=rect.position
	p.size=rect.size
	p.clip_contents=true
	var st=StyleBoxFlat.new()
	st.bg_color=color
	st.set_corner_radius_all(radius)
	if radius>0:
		st.set_border_width_all(3)
		st.border_color=GOLD
		st.shadow_color=Color(0.16,0.12,0.06,0.25)
		st.shadow_size=8
		st.shadow_offset=Vector2(0,5)
	p.add_theme_stylebox_override("panel",st)
	parent.add_child(p)
	return p

func image_at(parent:Control,path:String,rect:Rect2,cover:bool):
	var pic=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture=load(path)
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(pic)
	pic.position=rect.position
	pic.size=rect.size

func mode_card(rect:Rect2,path:String,title:String,subtitle:String,mode:String):
	var card=surface(self,rect,Color("fffcf2"),22)
	var wide=rect.size.x>400
	var iw=rect.size.x*0.52 if wide else rect.size.x-16
	var ih=rect.size.y-16 if wide else 164.0
	image_at(card,path,Rect2(8,8,iw,ih),true)
	var x=iw+24 if wide else 16.0
	var y=48.0 if wide else 173.0
	var tw=rect.size.x-x-20
	app.place_label(card,title,Rect2(x,y,tw,52),34,INK)
	app.place_label(card,subtitle,Rect2(x,y+52,tw,38),24,Color("76603f"))
	var hit=Button.new()
	hit.flat=true
	hit.position=Vector2.ZERO
	hit.size=rect.size
	card.add_child(hit)
	hit.pressed.connect(func(): app.open_mode(mode))
