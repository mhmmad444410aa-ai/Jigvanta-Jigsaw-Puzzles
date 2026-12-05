extends Control
var app:Control
const INK=Color("243b35")
const GOLD=Color("d8aa66")
const IVORY=Color("fff8e9")

func configure(owner_app:Control):
	app=owner_app
	var bg=ColorRect.new()
	bg.color=Color("eee5d3")
	bg.size=Vector2(720,app.screen_height)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var top=panel_at(self,Rect2(0,0,720,132),INK,0)
	image_at(top,"res://art/ui/emblem.svg",Rect2(20,18,96,96))
	app.place_label(top,"Jigvanta",Rect2(132,15,385,67),54,IVORY)
	app.place_label(top,app.phrase(["PIECE BY PIECE","قطعة بعد قطعة","PEÇA POR PEÇA","ДЕТАЛЬ ЗА ДЕТАЛЬЮ","PARÇA PARÇA"]),Rect2(134,82,370,31),21,GOLD)
	var settings=app.place_button(top,app.phrase(["Settings","الإعدادات","Ajustes","Настройки","Ayarlar"]),Rect2(522,36,174,66),app.show_languages,Color("24576d"))
	settings.add_theme_font_size_override("font_size",24)
	var scroll=preload("res://ui/touch_scroll.gd").new()
	scroll.name="HomeScroll"
	scroll.position=Vector2(0,140)
	scroll.size=Vector2(720,app.screen_height-160)
	add_child(scroll)
	var body=Control.new()
	body.custom_minimum_size=Vector2(694,1428)
	body.mouse_filter=Control.MOUSE_FILTER_PASS
	scroll.add_child(body)
	var hero=panel_at(body,Rect2(20,10,654,400),INK,24)
	image_at(hero,app.scenic_photos[app.daily_index()],Rect2(8,8,638,270))
	var strip=panel_at(hero,Rect2(8,284,638,108),INK,0)
	app.place_label(strip,app.phrase(["Daily puzzle","لغز اليوم","Desafio diário","Пазл дня","Günün yapbozu"]),Rect2(14,6,378,56),38,IVORY)
	app.place_label(strip,"24 "+app.w(7),Rect2(16,63,340,33),24,GOLD)
	app.place_button(strip,app.w(0),Rect2(408,14,216,80),app.daily_puzzle,Color("23864d"))
	var resume=app.place_button(body,app.w(1),Rect2(20,428,654,80),app.restore,Color("24576d"))
	resume.disabled=not FileAccess.file_exists(app.SAVE)
	app.place_label(body,app.phrase(["Find your challenge","اختر تحديك","Escolha seu desafio","Выберите пазл","Zorluğunu seç"]),Rect2(22,530,650,57),34,INK)
	mode_card(body,Rect2(20,600,654,238),app.scenic_photos[mini(1,app.scenic_photos.size()-1)],app.phrase(["Classic","كلاسيكي","Clássico","Классика","Klasik"]),"24–500 "+app.w(7),"classic")
	mode_card(body,Rect2(20,854,319,320),app.family_photos[0],app.phrase(["Kids","الأطفال","Crianças","Дети","Çocuklar"]),"4–12 "+app.w(7),"kids")
	mode_card(body,Rect2(355,854,319,320),app.family_photos[1],app.phrase(["Family","العائلة","Família","Семья","Aile"]),"12–96 "+app.w(7),"family")
	var stat=panel_at(body,Rect2(20,1192,654,100),Color("fffcf2"),18)
	app.place_label(stat,app.phrase(["Puzzle collection","مجموعة الألغاز","Coleção de puzzles","Коллекция","Yapboz koleksiyonu"]),Rect2(18,10,448,42),27,INK)
	app.place_label(stat,str(app.photo_credits.size())+"  •  "+app.phrase(["Offline","دون إنترنت","Offline","Офлайн","Çevrimdışı"]),Rect2(18,54,600,34),22,INK)
	var credits=app.place_button(body,app.phrase(["Photo credits","حقوق الصور","Créditos","Авторы фото","Fotoğraf kaynakları"]),Rect2(20,1310,654,80),app.show_credits,Color("24576d"))
	credits.add_theme_font_size_override("font_size",26)

func panel_at(parent:Control,rect:Rect2,color:Color,radius:int)->Panel:
	var p=Panel.new()
	p.position=rect.position
	p.size=rect.size
	p.clip_contents=true
	p.mouse_filter=Control.MOUSE_FILTER_PASS
	var st=StyleBoxFlat.new()
	st.bg_color=color
	st.set_corner_radius_all(radius)
	if radius>0:
		st.set_border_width_all(2)
		st.border_color=GOLD
		st.shadow_size=5
		st.shadow_color=Color(0.12,0.16,0.10,0.2)
	p.add_theme_stylebox_override("panel",st)
	parent.add_child(p)
	return p

func image_at(parent:Control,path:String,rect:Rect2):
	var pic=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var thumb:String="res://art/thumbs/"+path.get_file()
	pic.texture=load(thumb) if ResourceLoader.exists(thumb) else load(path)
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(pic)
	pic.position=rect.position
	pic.size=rect.size

func mode_card(parent:Control,rect:Rect2,path:String,title:String,subtitle:String,mode:String):
	var card=panel_at(parent,rect,Color("fffcf2"),20)
	var wide:bool=rect.size.x>400
	var iw:float=340.0 if wide else rect.size.x-16.0
	var ih:float=rect.size.y-16.0 if wide else 186.0
	image_at(card,path,Rect2(8,8,iw,ih))
	var x:float=iw+22.0 if wide else 16.0
	var y:float=38.0 if wide else 198.0
	var w:float=rect.size.x-x-14.0
	app.place_label(card,title,Rect2(x,y,w,50),34,INK)
	app.place_label(card,subtitle,Rect2(x,y+52,w,34),24,Color("76603f"))
	var hit=Button.new()
	hit.flat=true
	hit.size=rect.size
	hit.mouse_filter=Control.MOUSE_FILTER_PASS
	card.add_child(hit)
	hit.pressed.connect(func(): app.open_mode(mode))
