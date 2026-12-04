extends Control
var app: Control
func configure(owner_app: Control):
	app=owner_app
	var root=self
	var heading=app.place_label(root,app.w(6),Rect2(24,55,672,95),58,Color("ffe1a0"))
	if not app.capture_mode:
		root.modulate.a=0.0
		create_tween().tween_property(root,"modulate:a",1.0,0.26)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	app.play_effect("win")
	var stars=3 if app.hints_used==0 else (2 if app.hints_used<=maxi(1,app.cols*app.rows/4) else 1)
	var star=app.place_label(root,"★ ".repeat(stars)+"☆ ".repeat(3-stars),Rect2(24,155,672,100),68,Color("ffd15e"))
	star.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var surface=app.light_surface(root,Rect2(24,260,672,610))
	var pic=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture=app.tex
	pic.position=Vector2(16,16)
	pic.size=Vector2(640,480)
	surface.add_child(pic)
	var info=app.place_label(surface,str(app.cols*app.rows)+" "+app.w(7)+"   •   "+str(int(app.elapsed_seconds))+" s",Rect2(16,510,640,75),36,Color("fff4dc"))
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	app.place_button(root,app.phrase(["Next puzzle","اللغز التالي","Próximo puzzle","Следующий пазл","Sonraki yapboz"]),Rect2(24,900,672,100),func(): app.image_index=(app.image_index+1)%app.photos.size(); app.difficulty(),Color("23864d"))
	app.place_button(root,app.phrase(["Replay","إعادة اللعب","Jogar novamente","Повторить","Tekrar oyna"]),Rect2(24,1020,326,90),func(): app.start(false),Color("24576d"))
	app.place_button(root,app.w(5),Rect2(370,1020,326,90),app.show_home,Color("24576d"))
