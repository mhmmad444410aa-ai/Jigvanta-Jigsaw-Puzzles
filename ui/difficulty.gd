extends Control
var app: Control
const INK=Color("243b35")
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
	header.add_theme_stylebox_override("panel",surface(INK,0))
	add_child(header)
	app.populate_header(self,app.w(3),app.show_gallery)
	var frame=Panel.new()
	frame.position=Vector2(20,136)
	frame.size=Vector2(680,530)
	frame.add_theme_stylebox_override("panel",surface(Color("fffcf2"),22))
	add_child(frame)
	var preview=TextureRect.new()
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.texture=load(app.photos[app.image_index])
	preview.position=Vector2(10,10)
	preview.size=Vector2(660,510)
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
	preview.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	frame.add_child(preview)
	var heading=app.place_label(self,app.phrase(["Choose your challenge","اختر مستوى التحدي","Escolha seu desafio","Выберите сложность","Zorluk seç"]),Rect2(24,672,672,60),34,INK)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var choices:Array=[Vector2i(6,4),Vector2i(8,6),Vector2i(12,8),Vector2i(20,10)]
	if app.kids_mode: choices=[Vector2i(2,2),Vector2i(3,2),Vector2i(3,3),Vector2i(4,3)]
	elif app.play_mode=="family": choices=[Vector2i(4,3),Vector2i(6,4),Vector2i(8,6),Vector2i(12,8)]
	if not app.kids_mode and app.play_mode=="classic": choices.append_array([Vector2i(20,15),Vector2i(25,16),Vector2i(25,20)])
	var levels=[
		["Easy","سهل","Fácil","Легко","Kolay"],
		["Balanced","متوازن","Equilibrado","Средне","Dengeli"],
		["Challenging","صعب","Difícil","Сложно","Zor"],
		["Expert","خبير","Especialista","Эксперт","Uzman"],
		["Master","محترف","Mestre","Мастер","Usta"],
		["Extreme","صعب جدًا","Extremo","Экстрим","Çok zor"],
		["Legend","أسطوري","Lenda","Легенда","Efsane"]
	]
	var card_parent:Control=self
	if choices.size()>4:
		var scroll=preload("res://ui/touch_scroll.gd").new()
		scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
		scroll.name="ExpertScroll"
		scroll.position=Vector2(20,752)
		scroll.size=Vector2(680,app.screen_height-780)
		scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		var more=app.place_label(self,app.phrase(["Scroll for all 7 levels","مرّر لعرض المستويات السبعة","Role para ver 7 níveis","Прокрутите: 7 уровней","7 seviye için kaydır"]),Rect2(20,722,680,30),21,INK)
		more.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var content=Control.new()
		content.custom_minimum_size=Vector2(660,880)
		content.mouse_filter=Control.MOUSE_FILTER_PASS
		scroll.add_child(content)
		card_parent=content
	for i in range(choices.size()):
		var dims:Vector2i=choices[i]
		var card=Panel.new()
		card.position=Vector2(4+(i%2)*330,8+floori(float(i)/2)*216) if choices.size()>4 else Vector2(24+(i%2)*344,746+floori(float(i)/2)*216)
		card.size=Vector2(318,202) if choices.size()>4 else Vector2(328,202)
		card.add_theme_stylebox_override("panel",surface(Color("dce5d8") if i==1 else Color("fffcf2"),20))
		card.mouse_filter=Control.MOUSE_FILTER_PASS
		card_parent.add_child(card)
		var count=app.place_label(card,str(dims.x*dims.y),Rect2(12,5,304,84),64,INK)
		count.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var desc=app.place_label(card,app.w(7)+"  ·  "+app.phrase(levels[i]),Rect2(10,88,308,43),25,INK)
		desc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var b=app.place_button(card,app.w(0),Rect2(16,137,286,55) if choices.size()>4 else Rect2(16,137,296,55),func(): app.cols=dims.x; app.rows=dims.y; app.start(false),Color("23864d") if i==1 else Color("24576d"))
		b.add_theme_font_size_override("font_size",25)
	var footer=app.place_label(self,app.phrase(["Relax at your own pace","العب على راحتك","Jogue no seu ritmo","Играйте в своём темпе","Kendi hızında oyna"]),Rect2(24,1176,672,76),25,INK)
	footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if choices.size()>4: footer.hide()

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
