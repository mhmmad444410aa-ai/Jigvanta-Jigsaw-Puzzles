extends Control
var app: Control
func configure(owner_app: Control):
	app=owner_app
	var root=self
	var hero=TextureRect.new()
	hero.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hero.texture=load(app.scenic_photos[0])
	hero.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(hero)
	hero.size=Vector2(720,380)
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
	var brand=app.place_label(root,"JIGVANTA",Rect2(28,110,664,84),70,Color("ffe2a0"))
	brand.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_outline_color",Color("17233b"))
	brand.add_theme_constant_override("outline_size",8)
	var sub=app.place_label(root,"J I G S A W   P U Z Z L E S",Rect2(20,198,680,44),24,Color.WHITE)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	app.place_button(root,"⚙",Rect2(620,18,74,70),app.show_languages,Color("24576d"))
	app.place_button(root,app.phrase(["Daily puzzle","لغز اليوم","Desafio diário","Пазл дня","Günün yapbozu"]),Rect2(135,259,450,90),app.daily_puzzle,Color("23864d"))
	var h=app.place_label(root,app.phrase(["Choose your collection","اختر مجموعتك","Escolha sua coleção","Выберите коллекцию","Koleksiyonunu seç"]),Rect2(28,382,664,56),32,Color("fff1d5"))
	h.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	mode_card(root,Rect2(24,440,672,230),app.family_photos[0],app.phrase(["Kids","الأطفال","Crianças","Дети","Çocuklar"]),"4–12 "+app.w(7),"kids",Color("655197"))
	mode_card(root,Rect2(24,686,328,324),app.family_photos[1],app.phrase(["Family","العائلة","Família","Семья","Aile"]),"12–96 "+app.w(7),"family",Color("9b573d"))
	mode_card(root,Rect2(368,686,328,324),app.scenic_photos[mini(1,app.scenic_photos.size()-1)],app.phrase(["Classic","كلاسيكي","Clássico","Классика","Klasik"]),"24–200 "+app.w(7),"classic",Color("31567b"))
	var resume=app.place_button(root,app.w(1),Rect2(26,1040,326,92),app.restore,Color("24576d"))
	resume.disabled=not FileAccess.file_exists(app.SAVE)
	app.place_button(root,app.phrase(["Photo credits","حقوق الصور","Créditos","Авторы фото","Fotoğraf kaynakları"]),Rect2(368,1040,326,92),app.show_credits,Color("24576d")).add_theme_font_size_override("font_size",22)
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
	pic.size=Vector2(rect.size.x-16,rect.size.y-104)
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var title_label=app.place_label(card,title,Rect2(8,rect.size.y-100,rect.size.x-16,53),34,Color("fff5df"))
	title_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var details=app.place_label(card,subtitle,Rect2(8,rect.size.y-48,rect.size.x-16,38),24,Color("f5dfbc"))
	details.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var hit=Button.new()
	hit.flat=true
	hit.position=Vector2.ZERO
	hit.size=rect.size
	card.add_child(hit)
	hit.pressed.connect(func(): app.open_mode(mode))

