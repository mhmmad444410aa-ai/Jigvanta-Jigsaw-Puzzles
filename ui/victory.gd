extends Control
var app: Control
const INK=Color("243b35")
const IVORY=Color("fffcf2")
const GOLD=Color("d8aa66")
const STAR_FULL=preload("res://art/victory/star_full.svg")
const STAR_EMPTY=preload("res://art/victory/star_empty.svg")
const SPARKLES=preload("res://art/victory/sparkles.svg")
const CLOCK=preload("res://art/victory/clock.svg")
const PUZZLE=preload("res://art/victory/puzzle.svg")
const BULB=preload("res://art/victory/bulb.svg")

func configure(owner_app: Control):
	app=owner_app
	var bg=ColorRect.new()
	bg.color=Color("eee5d3")
	bg.size=Vector2(720,1280)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var top=surface(self,Rect2(0,0,720,308),INK,0,INK,0)
	var title=center(top,app.w(6),Rect2(24,24,672,76),55,IVORY)
	center(top,app.phrase(["A masterpiece completed","أكملت لوحة رائعة","Uma obra concluída","Картина собрана","Bir şaheser tamamlandı"]),Rect2(25,104,670,48),27,Color("e8c795"))
	var stars=3 if app.hints_used==0 else (2 if app.hints_used<=maxi(1,app.cols*app.rows/4) else 1)
	for i in range(3):
		var side:float=110.0 if i==1 else 88.0
		var pos=Vector2(360.0+float(i-1)*140.0-side/2.0,220.0-side/2.0)
		var disc=surface(top,Rect2(pos-Vector2(8,8),Vector2(side+16,side+16)),Color("334d42"),int(side/2.0+8),Color("668276"),2)
		var lit:bool=i<stars
		var icon=picture(disc,STAR_FULL if lit else STAR_EMPTY,Rect2(8,8,side,side),Color("f4c56c") if lit else Color("a3b0a6"))
		icon.pivot_offset=icon.size/2.0
		if lit and not app.capture_mode:
			icon.scale=Vector2(0.45,0.45)
			icon.modulate.a=0.0
			var tw=create_tween()
			tw.tween_interval(float(i)*0.14)
			tw.tween_property(icon,"modulate:a",1.0,0.18)
			tw.parallel().tween_property(icon,"scale",Vector2.ONE,0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var frame=surface(self,Rect2(24,328,672,510),Color("b68850"),24,Color("8a603b"),3)
	var mat=surface(frame,Rect2(12,12,648,486),IVORY,14,Color("f7d7a3"),4)
	var imagewell=surface(mat,Rect2(14,14,620,458),Color("243b35"),6,Color("b68850"),2)
	picture(imagewell,app.tex,Rect2(6,6,608,446),Color.WHITE)
	if not app.capture_mode:
		frame.pivot_offset=frame.size/2.0
		frame.scale=Vector2(0.96,0.96)
		create_tween().tween_property(frame,"scale",Vector2.ONE,0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var seconds:int=int(app.elapsed_seconds)
	var clock_text:String="%02d:%02d" % [floori(float(seconds)/60.0),seconds%60]
	stat(Rect2(24,858,216,132),PUZZLE,str(app.cols*app.rows),app.w(7))
	stat(Rect2(252,858,216,132),CLOCK,clock_text,app.phrase(["Time","الوقت","Tempo","Время","Süre"]))
	stat(Rect2(480,858,216,132),BULB,str(app.hints_used),app.phrase(["Hints","التلميحات","Dicas","Подсказки","İpuçları"]))
	var next=app.place_button(self,app.phrase(["Next puzzle","اللغز التالي","Próximo puzzle","Следующий пазл","Sonraki yapboz"]),Rect2(24,1012,672,95),func(): app.image_index=(app.image_index+1)%app.photos.size(); app.difficulty(),Color("23864d"))
	next.add_theme_font_size_override("font_size",34)
	app.place_button(self,app.phrase(["Replay","إعادة اللعب","Jogar novamente","Повторить","Tekrar oyna"]),Rect2(24,1124,328,88),func(): app.start(false),Color("24576d")).add_theme_font_size_override("font_size",26)
	app.place_button(self,app.w(5),Rect2(368,1124,328,88),app.show_home,Color("24576d"))
	celebrate(stars)
	app.play_effect("win")

func center(parent:Control,value:String,rect:Rect2,font_size:int,color:Color)->Label:
	var l:Label=app.place_label(parent,value,rect,font_size,color)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l

func surface(parent:Control,rect:Rect2,color:Color,radius:int,border_color:Color,width:int)->Panel:
	var p=Panel.new()
	p.position=rect.position
	p.size=rect.size
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var st=StyleBoxFlat.new()
	st.bg_color=color
	st.set_corner_radius_all(radius)
	st.set_border_width_all(width)
	st.border_color=border_color
	if radius>0:
		st.shadow_color=Color(0.16,0.12,0.06,0.20)
		st.shadow_size=6
		st.shadow_offset=Vector2(0,4)
	p.add_theme_stylebox_override("panel",st)
	parent.add_child(p)
	return p

func picture(parent:Control,texture:Texture2D,rect:Rect2,tint:Color)->TextureRect:
	var pic=TextureRect.new()
	pic.texture=texture
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.position=rect.position
	pic.size=rect.size
	pic.modulate=tint
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(pic)
	return pic

func stat(rect:Rect2,texture:Texture2D,value:String,caption:String):
	var card=surface(self,rect,IVORY,18,GOLD,2)
	picture(card,texture,Rect2(90,10,36,36),INK)
	center(card,value,Rect2(6,48,204,46),34,INK)
	center(card,caption,Rect2(6,95,204,30),20,Color("76603f"))

func celebrate(stars:int):
	var rng=RandomNumberGenerator.new()
	rng.seed=7281
	for i in range(6):
		var x:float=32.0 if i%2==0 else 652.0
		var y:float=45.0+float(i/2)*80.0
		picture(self,SPARKLES,Rect2(x,y,36,36),Color(0.94,0.76,0.40,0.65))
	if app.capture_mode: return
	for i in range(18+stars*6):
		var bit=ColorRect.new()
		bit.size=Vector2(rng.randf_range(5,10),rng.randf_range(9,17))
		bit.position=Vector2(rng.randf_range(10,700),rng.randf_range(-90,30))
		bit.color=[Color("d8aa66"),Color("f4c56c"),Color("8db7a0"),Color("fff5df")][i%4]
		bit.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(bit)
		var duration:float=rng.randf_range(0.8,1.5)
		var end_pos:Vector2=bit.position+Vector2(rng.randf_range(-40,40),rng.randf_range(190,310))
		var tw=create_tween().set_parallel(true)
		tw.tween_property(bit,"position",end_pos,duration)
		tw.tween_property(bit,"rotation",rng.randf_range(-3.0,3.0),duration)
		tw.tween_property(bit,"modulate:a",0.0,duration).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(bit.queue_free)
