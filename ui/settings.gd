extends Control
var app:Control
const INK=Color("243b35")
func configure(owner_app:Control):
	app=owner_app
	var bg=ColorRect.new()
	bg.color=Color("eee5d3")
	bg.size=Vector2(720,app.screen_height)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var header=ColorRect.new()
	header.color=INK
	header.size=Vector2(720,116)
	header.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(header)
	var back=app.place_button(self,app.phrase(["Back","رجوع","Voltar","Назад","Geri"]),Rect2(20,24,130,68),app.show_home,Color("24576d"))
	back.name="SettingsBack"
	var title=app.place_label(self,app.phrase(["Settings","الإعدادات","Configurações","Настройки","Ayarlar"]),Rect2(160,18,536,84),43,Color("fff5df"))
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var scroll=preload("res://ui/touch_scroll.gd").new()
	scroll.name="SettingsScroll"
	scroll.position=Vector2(0,128)
	scroll.size=Vector2(720,app.screen_height-150)
	add_child(scroll)
	var body=Control.new()
	body.custom_minimum_size=Vector2(690,1470 if is_instance_valid(app.ads_bridge) else 1230)
	scroll.add_child(body)
	app.place_label(body,app.phrase(["Game preferences","تفضيلات اللعبة","Preferências","Настройки игры","Oyun tercihleri"]),Rect2(30,14,660,64),32,INK)
	var sound=app.place_button(body,app.phrase(["Sound effects","المؤثرات الصوتية","Efeitos sonoros","Звуковые эффекты","Ses efektleri"])+": "+("ON ✓" if app.sound_enabled else "OFF ×"),Rect2(26,86,638,90),func(): app.sound_enabled=not app.sound_enabled; app.persist_rewards(); app.show_languages(),Color("23864d") if app.sound_enabled else Color("24576d"))
	sound.name="SettingsSound"
	var guide=app.place_button(body,app.phrase(["Board guide","دليل اللوحة","Guia do tabuleiro","Подсказка на поле","Tahta kılavuzu"])+": "+("✓" if app.preferred_guide else "×"),Rect2(26,194,638,90),func(): app.preferred_guide=not app.preferred_guide; app.persist_rewards(); app.show_languages(),Color("23864d") if app.preferred_guide else Color("24576d"))
	guide.name="SettingsGuide"
	app.place_label(body,app.w(2),Rect2(30,318,638,62),34,INK)
	var names={"en":"English","ar":"العربية","pt":"Português (Brasil)","ru":"Русский","tr":"Türkçe"}
	for i in range(5):
		var code:String=["en","ar","pt","ru","tr"][i]
		var b=app.place_button(body,str(names[code])+("  ✓" if app.lang==code else ""),Rect2(26,390+i*108,638,88),func(): app.select_language(code),Color("23864d") if app.lang==code else Color("24576d"))
		b.name="Language_"+code
	var footer=app.place_button(body,app.w(5),Rect2(26,962,638,100),app.show_home,Color("23864d"))
	footer.name="SettingsHome"

	var privacy=app.place_button(body,app.phrase(["Privacy policy","سياسة الخصوصية","Privacidade","Конфиденциальность","Gizlilik politikası"]),Rect2(26,1080,638,88),app.open_privacy_policy,Color("24576d"))
	privacy.add_theme_font_size_override("font_size",26)
	if is_instance_valid(app.ads_bridge):
		var ad_button=app.place_button(body,app.phrase(["Optional ads (adults)","إعلانات اختيارية للبالغين","Anúncios opcionais (adultos)","Реклама для взрослых","İsteğe bağlı reklamlar"])+": "+("ON" if app.ads_allowed else "OFF"),Rect2(26,1186,638,100),app.request_ad_permission,Color("24576d"))
		ad_button.add_theme_font_size_override("font_size",25)
